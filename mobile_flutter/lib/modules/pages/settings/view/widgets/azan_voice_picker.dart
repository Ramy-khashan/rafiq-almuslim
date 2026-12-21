import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:azan_alarm/azan_alarm.dart';
import 'package:flutter/material.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/prayer/azan_voices.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/settings_cubit.dart';

/// Bottom sheet listing the azan voices: listen, download and choose.
/// With [fajr] it also offers the Fajr-only recordings and "same as others".
Future<void> showAzanVoicePicker(BuildContext context, {required bool fajr}) {
  final cubit = SettingsCubit.getInstance(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.radius)),
    ),
    builder: (_) => _AzanVoicePicker(cubit: cubit, fajr: fajr),
  );
}

class _AzanVoicePicker extends StatefulWidget {
  const _AzanVoicePicker({required this.cubit, required this.fajr});

  final SettingsCubit cubit;
  final bool fajr;

  @override
  State<_AzanVoicePicker> createState() => _AzanVoicePickerState();
}

class _AzanVoicePickerState extends State<_AzanVoicePicker> {
  final AzanVoices _voices = AzanVoices.instance;
  String? _playing;
  Timer? _watch;

  /// '' stands for "same voice as the other prayers" (Fajr list only).
  late String _selected = widget.fajr
      ? widget.cubit.state.fajrVoice
      : widget.cubit.state.azanVoice;

  List<AzanVoice> get _items => widget.fajr
      ? [...AzanVoices.all.where((v) => v.fajrOnly), ...AzanVoices.general]
      : AzanVoices.general;

  @override
  void dispose() {
    _watch?.cancel();
    if (_playing != null) AzanAlarm.stopPreview();
    super.dispose();
  }

  Future<void> _togglePreview(AzanVoice v) async {
    _watch?.cancel();
    if (_playing == v.id) {
      await AzanAlarm.stopPreview();
      setState(() => _playing = null);
      return;
    }
    setState(() => _playing = v.id);
    await AzanAlarm.preview(
      sound: _voices.soundFor(v.id),
      volume: widget.cubit.state.azanVolume,
    );
    // Reset the button when the recording ends by itself.
    _watch = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!await AzanAlarm.isPreviewPlaying() && mounted) {
        t.cancel();
        setState(() => _playing = null);
      }
    });
  }

  Future<void> _choose(String id) async {
    setState(() => _selected = id);
    if (widget.fajr) {
      await widget.cubit.setFajrVoice(id);
    } else {
      await widget.cubit.setAzanVoice(id);
    }
  }

  Future<void> _tap(AzanVoice v) async {
    if (_voices.isReady(v)) return _choose(v.id);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _voices.download(v);
    if (!mounted) return;
    if (ok) {
      await _choose(v.id);
    } else if (_voices.failed(v)) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('تعذّر تحميل الأذان، تأكد من الاتصال بالإنترنت'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          SizedBox(height: 10.height),
          Container(
            width: 40.width,
            height: 4,
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20.width,
              14.height,
              20.width,
              4.height,
            ),
            child: Text(
              widget.fajr ? 'أذان الفجر' : 'صوت المؤذن',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 20.fontSize,
                fontWeight: FontWeight.w800,
                color: palette.text,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.width),
            child: Text(
              'الأصوات غير المحمّلة تُحمَّل مرة واحدة وتعمل بعدها بدون إنترنت.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 12.fontSize,
                color: palette.textSub,
              ),
            ),
          ),
          SizedBox(height: 8.height),
          Expanded(
            child: ListenableBuilder(
              listenable: _voices,
              builder: (context, _) => ListView(
                controller: scroll,
                padding: EdgeInsets.fromLTRB(12.width, 0, 12.width, 24.height),
                children: [
                  if (widget.fajr)
                    _VoiceRow(
                      title: 'أذان باقي الصلوات نفسه',
                      subtitle: 'يستخدم صوت المؤذن المختار',
                      selected: _selected.isEmpty,
                      onTap: () => _choose(''),
                    ),
                  for (final v in _items)
                    _VoiceRow(
                      title: v.name,
                      subtitle: v.fajrOnly
                          ? 'خاص بالفجر (الصلاة خير من النوم)'
                          : v.isBundled
                          ? 'مدمج في التطبيق'
                          : _voices.isReady(v)
                          ? 'محمّل على الجهاز'
                          : 'يحتاج إلى تحميل (١–٤ م.ب)',
                      selected: _selected == v.id,
                      progress: _voices.progressOf(v),
                      ready: _voices.isReady(v),
                      playing: _playing == v.id,
                      onTap: () => _tap(v),
                      onPreview: _voices.isReady(v)
                          ? () => _togglePreview(v)
                          : null,
                      onCancel: () => _voices.cancel(v),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.progress,
    this.ready = true,
    this.playing = false,
    this.onPreview,
    this.onCancel,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final double? progress;
  final bool ready;
  final bool playing;
  final VoidCallback? onPreview;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final Widget trailing;
    if (progress != null) {
      trailing = IconButton(
        tooltip: 'إيقاف التحميل',
        onPressed: onCancel,
        icon: SizedBox.square(
          dimension: 24.radius,
          child: CircularProgressIndicator(
            value: progress! > 0 ? progress : null,
            strokeWidth: 2.5,
            color: AppColors.primary,
            backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          ),
        ),
      );
    } else if (!ready) {
      trailing = Icon(
        PhosphorIconsRegular.downloadSimple,
        color: AppColors.primary,
        size: 24.radius,
      );
    } else if (onPreview != null) {
      trailing = IconButton(
        tooltip: playing ? 'إيقاف' : 'استماع',
        onPressed: onPreview,
        icon: Icon(
          playing ? PhosphorIconsFill.stopCircle : PhosphorIconsFill.playCircle,
          color: AppColors.primary,
          size: 30.radius,
        ),
      );
    } else {
      trailing = const SizedBox.shrink();
    }
    return Container(
      margin: EdgeInsets.only(bottom: 8.height),
      decoration: BoxDecoration(
        color: selected ? palette.primaryBg : palette.card,
        borderRadius: BorderRadius.circular(16.radius),
        border: Border.all(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.08),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.radius),
        ),
        leading: Icon(
          selected
              ? PhosphorIconsFill.radioButton
              : PhosphorIconsRegular.circle,
          color: selected ? AppColors.primary : palette.textSub,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontSize: 15.fontSize,
            fontWeight: FontWeight.w700,
            color: palette.text,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontFamily: AppFonts.kitab,
            fontSize: 11.5.fontSize,
            color: palette.textSub,
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}
