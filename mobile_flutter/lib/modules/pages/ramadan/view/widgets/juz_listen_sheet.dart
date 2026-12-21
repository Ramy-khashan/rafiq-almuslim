import 'dart:async';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/services/worship/khatma_service.dart';
import '../../../../../core/utils/constant/app_assets.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../../core/utils/functions/responsive.dart';
import '../../../../../core/utils/functions/service_locator.dart';
import '../../../audio_player/controller/audio_player_cubit.dart';
import '../../../hifz/model/hifz_models.dart';

String _n(int v) => convertToArabic('$v');

/// Every (surah, ayah) of juz [juz] (1..30), in order.
List<(int, int)> juzAyahs(int juz, List<FullQuranModel> surahs) {
  final (s0, a0) = Mushaf.juzStartAyah[juz - 1];
  final end = juz == 30 ? (115, 1) : Mushaf.juzStartAyah[juz];
  final out = <(int, int)>[];
  var s = s0;
  var a = a0;
  while (s < end.$1 || (s == end.$1 && a < end.$2)) {
    out.add((s, a));
    if (a >= surahs[s - 1].versesCount) {
      s++;
      a = 1;
    } else {
      a++;
    }
  }
  return out;
}

/// Plays juz [juz] ayah by ayah (streamed from everyayah.com) while open.
Future<void> showJuzListenSheet(BuildContext context, int juz) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.radius)),
    ),
    builder: (_) => _JuzListenSheet(juz: juz),
  );
}

class _JuzListenSheet extends StatefulWidget {
  const _JuzListenSheet({required this.juz});
  final int juz;

  @override
  State<_JuzListenSheet> createState() => _JuzListenSheetState();
}

class _JuzListenSheetState extends State<_JuzListenSheet> {
  AudioPlayer? _player;
  List<(int, int)> _ayahs = const [];
  List<FullQuranModel> _surahs = const [];
  HifzReciter _reciter = HifzReciter.alafasy;
  int _index = 0;
  bool _playing = false;
  bool _loading = true;
  String? _error;
  final List<StreamSubscription<dynamic>> _subs = [];

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _surahs = await FullQuranModelLoader.loadAll();
      _ayahs = juzAyahs(widget.juz, _surahs);
      // just_audio_background allows a single player.
      await sl<AudioPlayerCubit>().release();
      await _disposePlayer();
      final art = await AppAssets.getArtUri();
      final p = _player = AudioPlayer();
      _subs
        ..add(
          p.currentIndexStream.listen((i) {
            if (i != null && mounted) setState(() => _index = i);
          }),
        )
        ..add(
          p.playingStream.listen((v) {
            if (mounted) setState(() => _playing = v);
          }),
        );
      await p.setAudioSources([
        for (var i = 0; i < _ayahs.length; i++)
          AudioSource.uri(
            Uri.parse(_reciter.url(_ayahs[i].$1, _ayahs[i].$2)),
            tag: MediaItem(
              id: 'juz-${widget.juz}-$i-${_reciter.name}',
              title: 'الجزء ${_n(widget.juz)} - ${_label(i)}',
              album: _reciter.label,
              artUri: art,
            ),
          ),
      ], initialIndex: _index.clamp(0, _ayahs.length - 1));
      if (mounted) setState(() => _loading = false);
      p.play();
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'تعذّر تشغيل الجزء، تأكد من الاتصال بالإنترنت';
        });
      }
    }
  }

  String _label(int i) {
    if (i >= _ayahs.length || _surahs.isEmpty) return '';
    final (s, a) = _ayahs[i];
    return 'سورة ${_surahs[s - 1].arabicName} • آية ${_n(a)}';
  }

  Future<void> _disposePlayer() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final p = _player;
    return Padding(
      padding: EdgeInsets.fromLTRB(20.width, 14.height, 20.width, 20.height),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الاستماع للجزء ${_n(widget.juz)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontWeight: FontWeight.w800,
              fontSize: 19.fontSize,
              color: palette.text,
            ),
          ),
          SizedBox(height: 6.height),
          Text(
            _loading ? 'جارٍ التحضير…' : (_error ?? _label(_index)),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 15.fontSize,
              color: _error == null ? palette.primary : palette.error,
            ),
          ),
          SizedBox(height: 10.height),
          if (_ayahs.isNotEmpty)
            LinearProgressIndicator(
              value: (_index + 1) / _ayahs.length,
              color: AppColors.secondary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            ),
          SizedBox(height: 14.height),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: 'الآية السابقة',
                onPressed: p?.seekToPrevious,
                icon: const Icon(PhosphorIconsFill.skipForward),
              ),
              SizedBox(width: 18.width),
              SizedBox.square(
                dimension: 64.radius,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  tooltip: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                  onPressed: p == null
                      ? (_error != null ? _start : null)
                      : (_playing ? p.pause : p.play),
                  icon: Icon(
                    _error != null
                        ? PhosphorIconsRegular.arrowClockwise
                        : _playing
                        ? PhosphorIconsFill.pause
                        : PhosphorIconsFill.play,
                    size: 34.radius,
                  ),
                ),
              ),
              SizedBox(width: 18.width),
              IconButton.filledTonal(
                tooltip: 'الآية التالية',
                onPressed: p?.seekToNext,
                icon: const Icon(PhosphorIconsFill.skipBack),
              ),
            ],
          ),
          SizedBox(height: 12.height),
          DropdownButtonFormField<HifzReciter>(
            initialValue: _reciter,
            decoration: const InputDecoration(labelText: 'القارئ'),
            items: [
              for (final r in HifzReciter.values)
                DropdownMenuItem(value: r, child: Text(r.label)),
            ],
            onChanged: (r) {
              if (r == null || r == _reciter) return;
              _reciter = r;
              _start();
            },
          ),
        ],
      ),
    );
  }
}
