import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/services.dart';

import '../../../../../core/components/error_retry_view.dart';
import '../../../../../core/components/loading_item.dart';
import '../../../../../core/components/share/share_sheet.dart';
import '../../../../../core/models/color_model.dart';
import '../../../../../core/models/mushaf_layout.dart';
import '../../../../../core/models/quran_models.dart';
import '../../../../../core/services/data_init/data_init_service.dart';
import '../../../../../core/services/mushaf/mushaf_fonts.dart';
import '../../../../../core/services/share/share_content.dart';
import '../../../../../core/utils/constant/app_colors.dart';
import '../../../../../core/utils/constant/app_fonts.dart';
import '../../../../../core/utils/constant/app_links.dart';
import '../../../../../core/utils/functions/convert_to_arabic.dart';
import 'mushaf_text_page.dart';

/// One mushaf page: loads its layout and font (downloading the font when
/// needed), with a loading indicator and a retry button on failure.
///
/// Long-press an ayah to select it, then tap other ayahs to add / remove
/// them; the bar at the bottom shares or copies the selection.
class MushafPage extends StatefulWidget {
  const MushafPage({super.key, required this.page, required this.surahs});

  final int page;
  final List<FullQuranModel> surahs;

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  late Future<(MushafPageLayout, String)> _data = _load();

  /// Selected (surah, ayah) pairs.
  final Set<(int, int)> _selected = {};
  bool _busy = false;

  Future<(MushafPageLayout, String)> _load() async {
    final page = widget.page;
    final results = await Future.wait<Object>([
      MushafLayoutRepository.page(page),
      MushafFonts.load(page),
    ]);
    // Neighbours already on disk load in the background so swiping is
    // instant.
    MushafFonts.warm(page + 1);
    MushafFonts.warm(page - 1);
    return (results[0] as MushafPageLayout, results[1] as String);
  }

  void _retry() {
    setState(() {
      _data = _load();
    });
  }

  void _toggle(int surah, int ayah) {
    setState(() {
      if (!_selected.remove((surah, ayah))) _selected.add((surah, ayah));
    });
  }

  void _clear() => setState(_selected.clear);

  /// The selected ayahs' texts, in mushaf order.
  Future<List<SharedAyah>> _selectedAyahs() async {
    final keys = _selected.toList()
      ..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    final texts = <int, List<QuranModel>>{};
    return [
      for (final (surah, ayah) in keys)
        SharedAyah(
          surahName: widget.surahs[surah - 1].arabicName,
          ayah: ayah,
          text: (texts[surah] ??= await DataInitService.instance.getQuranSurah(
            surah,
          ))[ayah - 1].textAr,
        ),
    ];
  }

  Future<void> _withAyahs(
    Future<void> Function(ShareContent content) action,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action(ShareContent.ayahs(await _selectedAyahs()));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تعذّر تحميل نص الآيات، تحقق من اتصالك')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _withAyahs((content) async {
    if (!mounted) return;
    await showShareSheet(context, content);
    if (mounted) _clear();
  });

  Future<void> _copy() => _withAyahs((content) async {
    await Clipboard.setData(
      ClipboardData(text: content.toPlainText(AppLinks.shareLink)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ الآيات')));
    _clear();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(MushafPageLayout, String)>(
      future: _data,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const LoadingItem();
        }
        final data = snap.data;
        if (snap.hasError || data == null) {
          return ErrorRetryView(
            icon: PhosphorIconsRegular.cloudSlash,
            message: 'تعذّر تحميل الصفحة',
            onRetry: _retry,
          );
        }
        final selecting = _selected.isNotEmpty;
        return PopScope(
          // Back clears the selection first.
          canPop: !selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _clear();
          },
          child: Stack(
            children: [
              MushafTextPage(
                layout: data.$1,
                family: data.$2,
                selected: _selected,
                onAyahTap: selecting ? _toggle : null,
                onAyahLongPress: _toggle,
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 34,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: selecting
                      ? _SelectionBar(
                          count: _selected.length,
                          busy: _busy,
                          onShare: _share,
                          onCopy: _copy,
                          onClose: _clear,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "٣ آيات" with share / copy / cancel, floating over the page.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.busy,
    required this.onShare,
    required this.onCopy,
    required this.onClose,
  });

  final int count;
  final bool busy;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final label = switch (count) {
      1 => 'آية واحدة',
      2 => 'آيتان',
      <= 10 => '${convertToArabic('$count')} آيات',
      _ => '${convertToArabic('$count')} آية',
    };
    return Center(
      child: Material(
        color: context.palette.card,
        elevation: 6,
        shadowColor: Colors.black38,
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.6)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'إلغاء التحديد',
                onPressed: onClose,
                icon: const Icon(PhosphorIconsRegular.x),
              ),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.kitab,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.palette.text,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'نسخ',
                onPressed: busy ? null : onCopy,
                icon: const Icon(PhosphorIconsRegular.copy),
              ),
              IconButton(
                tooltip: 'مشاركة',
                onPressed: busy ? null : onShare,
                icon: busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        PhosphorIconsRegular.export,
                        color: AppColors.primary,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
