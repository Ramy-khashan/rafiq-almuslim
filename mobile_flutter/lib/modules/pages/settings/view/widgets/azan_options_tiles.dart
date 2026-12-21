import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:azan_alarm/azan_alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/services/prayer/azan_settings.dart';
import '../../../../../core/services/prayer/azan_voices.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../controller/settings_cubit.dart';
import 'azan_voice_picker.dart';
import 'settings_card.dart';
import 'settings_tiles.dart';

/// Muezzin voice, Fajr voice and azan volume (Android: played natively).
class AzanVoiceTiles extends StatelessWidget {
  const AzanVoiceTiles({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AzanAlarm.supported) return const SizedBox.shrink();
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (a, b) =>
          a.azanSound != b.azanSound ||
          a.azanVoice != b.azanVoice ||
          a.fajrVoice != b.fajrVoice ||
          a.azanVolume != b.azanVolume ||
          a.busy != b.busy,
      builder: (context, s) {
        final on = s.azanSound;
        return Column(
          children: [
            const SettingsDivider(),
            NavigationTile(
              icon: PhosphorIconsRegular.userSound,
              iconColor: const Color(0xFF0EA5E9),
              title: 'صوت المؤذن',
              subtitle: AzanVoices.byId(s.azanVoice).name,
              enabled: on,
              onTap: () => showAzanVoicePicker(context, fajr: false),
            ),
            const SettingsDivider(),
            NavigationTile(
              icon: PhosphorIconsFill.moonStars,
              iconColor: const Color(0xFF8B5CF6),
              title: 'أذان الفجر',
              subtitle: s.fajrVoice.isEmpty
                  ? 'أذان باقي الصلوات نفسه'
                  : AzanVoices.byId(s.fajrVoice).name,
              enabled: on,
              onTap: () => showAzanVoicePicker(context, fajr: true),
            ),
            const SettingsDivider(),
            _VolumeTile(state: s, enabled: on && !s.busy),
          ],
        );
      },
    );
  }
}

class _VolumeTile extends StatefulWidget {
  const _VolumeTile({required this.state, required this.enabled});

  final SettingsState state;
  final bool enabled;

  @override
  State<_VolumeTile> createState() => _VolumeTileState();
}

class _VolumeTileState extends State<_VolumeTile> {
  bool _testing = false;
  Timer? _watch;

  @override
  void dispose() {
    _watch?.cancel();
    if (_testing) AzanAlarm.stopPreview();
    super.dispose();
  }

  Future<void> _test() async {
    if (_testing) {
      await AzanAlarm.stopPreview();
      setState(() => _testing = false);
      return;
    }
    setState(() => _testing = true);
    await AzanAlarm.preview(
      sound: AzanVoices.instance.soundFor(widget.state.azanVoice),
      volume: widget.state.azanVolume,
    );
    _watch?.cancel();
    _watch = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!await AzanAlarm.isPreviewPlaying() && mounted) {
        t.cancel();
        setState(() => _testing = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = SettingsCubit.getInstance(context);
    final v = widget.state.azanVolume;
    final pct = convertToArabic((v * 100).round().toString());
    return SettingsTile(
      icon: v < 0.34
          ? PhosphorIconsRegular.speakerX
          : v < 0.67
          ? PhosphorIconsRegular.speakerLow
          : PhosphorIconsRegular.speakerHigh,
      iconColor: AppColors.primary,
      title: 'مستوى صوت الأذان ($pct٪)',
      subtitle: 'لا يغيّر صوت الهاتف إلا أثناء الأذان',
      enabled: widget.enabled,
      trailing: IconButton(
        tooltip: _testing ? 'إيقاف التجربة' : 'تجربة الصوت',
        onPressed: widget.enabled ? _test : null,
        icon: Icon(
          _testing ? PhosphorIconsFill.stopCircle : PhosphorIconsFill.playCircle,
          color: AppColors.primary,
          size: 30.radius,
        ),
      ),
    ).withBelow(
      Slider(
        value: v,
        min: 0.1,
        max: 1,
        divisions: 9,
        activeColor: AppColors.primary,
        onChanged: widget.enabled ? cubit.previewVolume : null,
        onChangeEnd: widget.enabled
            ? (x) {
                cubit.setAzanVolume(x);
                if (_testing) {
                  AzanAlarm.preview(
                    sound: AzanVoices.instance.soundFor(widget.state.azanVoice),
                    volume: x,
                  );
                }
              }
            : null,
      ),
    );
  }
}

/// «اقتربت صلاة العصر» a few minutes before each enabled prayer.
class PreAlertTiles extends StatelessWidget {
  const PreAlertTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = SettingsCubit.getInstance(context);
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (a, b) =>
          a.preAlert != b.preAlert ||
          a.preMinutes != b.preMinutes ||
          a.preVoice != b.preVoice ||
          a.busy != b.busy,
      builder: (context, s) {
        final minutes = AzanSettings.spokenMinutes(s.preMinutes);
        return SettingsCard(
          children: [
            ToggleTile(
              icon: PhosphorIconsFill.bellRinging,
              iconColor: AppColors.secondaryDark,
              title: 'تنبيه قبل الصلاة',
              subtitle: s.preAlert
                  ? '«اقتربت صلاة العصر» قبل الأذان بـ$minutes'
                  : 'تذكير قبل دخول وقت كل صلاة مفعّلة',
              value: s.preAlert,
              enabled: !s.busy,
              onChanged: cubit.setPreAlert,
            ),
            if (s.preAlert) ...[
              const SettingsDivider(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16.width,
                  8.height,
                  16.width,
                  12.height,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'قبل الأذان بـ',
                      style: TextStyle(
                        fontFamily: AppFonts.kitab,
                        fontSize: 13.fontSize,
                        color: context.palette.textSub,
                      ),
                    ),
                    SizedBox(height: 8.height),
                    Wrap(
                      spacing: 8.width,
                      runSpacing: 8.height,
                      children: [
                        for (final m in AzanSettings.preMinuteOptions)
                          ChoiceChip(
                            label: Text(
                              '${convertToArabic(m.toString())} دقيقة',
                              style: TextStyle(
                                fontFamily: AppFonts.kitab,
                                fontSize: 13.fontSize,
                                color: s.preMinutes == m
                                    ? Colors.white
                                    : context.palette.text,
                              ),
                            ),
                            selected: s.preMinutes == m,
                            selectedColor: AppColors.primary,
                            showCheckmark: false,
                            onSelected: s.busy
                                ? null
                                : (_) => cubit.setPreMinutes(m),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (AzanAlarm.supported) ...[
                const SettingsDivider(),
                _PreVoiceTile(state: s),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _PreVoiceTile extends StatefulWidget {
  const _PreVoiceTile({required this.state});

  final SettingsState state;

  @override
  State<_PreVoiceTile> createState() => _PreVoiceTileState();
}

class _PreVoiceTileState extends State<_PreVoiceTile> {
  /// Null until checked.
  bool? _arabicVoice;

  @override
  void initState() {
    super.initState();
    AzanAlarm.arabicVoiceAvailable().then((ok) {
      if (mounted) setState(() => _arabicVoice = ok);
    });
  }

  Future<void> _test() async {
    final ok = await AzanAlarm.speak(
      text:
          'اقترب موعد صلاة العصر، بعد ${AzanSettings.spokenMinutes(widget.state.preMinutes)}',
      volume: widget.state.azanVolume,
    );
    if (!ok && mounted) setState(() => _arabicVoice = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final cubit = SettingsCubit.getInstance(context);
    final missing = _arabicVoice == false;
    return Column(
      children: [
        SettingsTile(
          icon: PhosphorIconsRegular.megaphone,
          iconColor: const Color(0xFF0EA5E9),
          title: 'تنبيه صوتي',
          subtitle: missing
              ? 'لا يوجد صوت عربي على الجهاز؛ سيُستخدم صوت الإشعار'
              : 'ينطق: «اقترب موعد صلاة العصر»',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'تجربة',
                onPressed: s.preVoice ? _test : null,
                icon: Icon(
                  PhosphorIconsFill.playCircle,
                  color: AppColors.primary,
                  size: 28.radius,
                ),
              ),
              Switch.adaptive(
                value: s.preVoice,
                onChanged: s.busy ? null : cubit.setPreVoice,
                activeThumbColor: AppColors.primary,
              ),
            ],
          ),
        ),
        if (missing && s.preVoice)
          Padding(
            padding: EdgeInsets.fromLTRB(16.width, 0, 16.width, 12.height),
            child: Text(
              'لتفعيل النطق: إعدادات الهاتف ← تحويل النص إلى كلام ← تثبيت بيانات الصوت ← العربية.',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 11.5.fontSize,
                color: AppColors.secondaryDark,
              ),
            ),
          ),
      ],
    );
  }
}

extension on Widget {
  /// This tile with [below] under it (e.g. a slider spanning the width).
  Widget withBelow(Widget below) => Column(
    children: [
      this,
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.width),
        child: below,
      ),
    ],
  );
}
