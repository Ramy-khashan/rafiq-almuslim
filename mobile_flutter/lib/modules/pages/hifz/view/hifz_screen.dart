import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/components/error_retry_view.dart';
import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/models/quran_models.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/functions/convert_to_arabic.dart';
import '../../../../core/utils/functions/responsive.dart';
import '../controller/hifz_cubit.dart';
import '../model/hifz_models.dart';

/// Memorization player: the ayah being recited, where the child is in the
/// repetitions, and big simple controls.
class HifzScreen extends StatelessWidget {
  const HifzScreen({super.key, required this.surahName, required this.ayahs});

  final String surahName;

  /// Every ayah of the surah (index 0 = ayah 1).
  final List<QuranModel> ayahs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'حفظ $surahName',
        leadingIconColor: context.isDarkTheme
            ? Colors.white
            : AppColors.primaryDark,
        titleStyle: TextStyle(
          color: context.isDarkTheme ? Colors.white : AppColors.primaryDark,
          fontWeight: FontWeight.w500,
          fontSize: 23.fontSize,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<HifzCubit, HifzState>(
          builder: (context, state) {
            final cubit = HifzCubit.get(context);
            return switch (state.status) {
              HifzStatus.preparing => _Preparing(
                done: state.prepared,
                total: cubit.settings.ayahCount,
              ),
              HifzStatus.error => ErrorRetryView(
                message: 'تعذّر تحميل التلاوة، تأكد من الاتصال بالإنترنت',
                onRetry: cubit.start,
              ),
              HifzStatus.ready => _Player(
                state: state,
                settings: cubit.settings,
                ayahs: ayahs,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _Preparing extends StatelessWidget {
  const _Preparing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 64.radius,
              child: CircularProgressIndicator(
                value: total == 0 ? null : done / total,
                strokeWidth: 5,
                color: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
            SizedBox(height: 18.height),
            Text(
              'جارٍ تجهيز الآيات ${convertToArabic('$done')} من ${convertToArabic('$total')}',
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 17.fontSize,
                color: palette.text,
              ),
            ),
            SizedBox(height: 6.height),
            Text(
              'تُحمَّل مرة واحدة، ثم تعمل بعد ذلك دون إنترنت',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.kitab,
                fontSize: 14.fontSize,
                color: palette.textSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required this.state,
    required this.settings,
    required this.ayahs,
  });

  final HifzState state;
  final HifzSettings settings;
  final List<QuranModel> ayahs;

  String _n(int n) => convertToArabic('$n');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cubit = HifzCubit.get(context);
    final step = state.step;
    final round = settings.isContinuous ? state.round : step.round;
    final ayahIndex = step.ayah - 1;
    final text = ayahIndex < ayahs.length ? ayahs[ayahIndex].textAr : '';
    final progress = state.steps.length <= 1
        ? 1.0
        : state.index / (state.steps.length - 1);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.width, 20.height, 20.width, 24.height),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: box.maxHeight - 44.height,
            maxWidth: 640,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8.width,
                runSpacing: 8.height,
                children: [
                  _Counter(
                    label: 'الآية',
                    value:
                        '${_n(step.ayah - settings.from + 1)} من ${_n(settings.ayahCount)}',
                  ),
                  _Counter(
                    label: state.locked ? 'تكرار مستمر' : 'التكرار',
                    value: state.locked
                        ? '${_n(state.lockCount)} • ∞'
                        : '${_n(step.repetition)} من ${_n(settings.ayahRepeat)}',
                    highlight: true,
                  ),
                  if (state.memorized.isNotEmpty)
                    _Counter(
                      label: 'حفظت',
                      value:
                          '${_n(state.memorized.length)} من ${_n(settings.ayahCount)}',
                    ),
                  _Counter(
                    label: 'المقطع',
                    value: settings.isContinuous
                        ? '${_n(round)} • مستمر'
                        : '${_n(round)} من ${_n(settings.rangeRepeat)}',
                  ),
                ],
              ),
              SizedBox(height: 24.height),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                child: Container(
                  key: ValueKey(step.ayah),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.width,
                    vertical: 28.height,
                  ),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(24.radius),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$text ﴿${_n(step.ayah)}﴾',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.kitab,
                      fontSize: 28.fontSize,
                      height: 2,
                      color: palette.text,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 28.height),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: settings.isContinuous ? null : progress,
                  minHeight: 8.height,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                ),
              ),
              if (state.finished) ...[
                SizedBox(height: 14.height),
                Text(
                  state.allMemorized(settings.ayahCount)
                      ? 'ما شاء الله! حفظت كل الآيات 🌟'
                      : 'ما شاء الله! أتممت المقطع 🌟',
                  style: TextStyle(
                    fontFamily: AppFonts.kitab,
                    fontSize: 18.fontSize,
                    fontWeight: FontWeight.w700,
                    color: palette.primary,
                  ),
                ),
              ],
              SizedBox(height: 24.height),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'الآية السابقة',
                    iconSize: 30.radius,
                    onPressed: step.ayah > settings.from
                        ? () => cubit.skipAyah(-1)
                        : null,
                    icon: const Icon(PhosphorIconsFill.skipForward),
                  ),
                  SizedBox(width: 24.width),
                  SizedBox.square(
                    dimension: 84.radius,
                    child: IconButton.filled(
                      tooltip: state.playing ? 'إيقاف مؤقت' : 'تشغيل',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      iconSize: 44.radius,
                      onPressed: cubit.togglePlay,
                      icon: Icon(
                        state.playing
                            ? PhosphorIconsFill.pause
                            : state.finished
                            ? PhosphorIconsRegular.arrowCounterClockwise
                            : PhosphorIconsFill.play,
                      ),
                    ),
                  ),
                  SizedBox(width: 24.width),
                  IconButton.filledTonal(
                    tooltip: 'الآية التالية',
                    iconSize: 30.radius,
                    onPressed: step.ayah < settings.to
                        ? () => cubit.skipAyah(1)
                        : null,
                    icon: const Icon(PhosphorIconsFill.skipBack),
                  ),
                ],
              ),
              SizedBox(height: 18.height),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10.width,
                runSpacing: 10.height,
                children: [
                  state.locked
                      ? FilledButton.icon(
                          onPressed: cubit.toggleLock,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.primaryDark,
                          ),
                          icon: const Icon(PhosphorIconsRegular.infinity),
                          label: const Text('أوقف التكرار المستمر'),
                        )
                      : OutlinedButton.icon(
                          onPressed: cubit.toggleLock,
                          icon: const Icon(PhosphorIconsRegular.infinity),
                          label: const Text('كرّر هذه الآية بلا حد'),
                        ),
                  FilledButton.icon(
                    onPressed: cubit.markMemorized,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(PhosphorIconsFill.checkCircle),
                    label: const Text('حفظتها، التالية'),
                  ),
                ],
              ),
              SizedBox(height: 10.height),
              Text(
                settings.reciter.label,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 14.fontSize,
                  color: palette.textSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = highlight ? Colors.white : palette.primary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.width, vertical: 8.height),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary : palette.primaryBg,
        borderRadius: BorderRadius.circular(14.radius),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 12.fontSize,
              color: fg.withValues(alpha: 0.8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppFonts.kitab,
              fontSize: 16.fontSize,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
