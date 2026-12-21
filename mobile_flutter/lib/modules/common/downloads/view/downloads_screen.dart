import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/components/gradient_app_bar.dart';
import '../../../../core/data/hadith_data.dart';
import '../../../../core/data/tafsir_books.dart';
import '../../../../core/repository/azkar/azkar_audio_repository.dart';
import '../../../../core/models/color_model.dart';
import '../../../../core/services/download/storage_paths.dart';
import '../../../../core/utils/constant/app_colors.dart';
import '../../../../core/utils/constant/app_fonts.dart';
import '../../../../core/utils/constant/app_string.dart';
import '../../../../core/utils/functions/responsive.dart';
import 'mixins/download_actions_mixin.dart';
import 'widgets/audio_downloads_tile.dart';
import 'widgets/download_card.dart';
import 'widgets/pack_tile.dart';

/// Lists every downloadable pack with its status, size and actions.
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen>
    with DownloadActionsMixin {
  /// Row builders, built once; the list builds rows lazily.
  late final List<WidgetBuilder> _rows = [
    (_) => const DownloadSection('المحتوى الأساسي'),
    (_) => PackTile(
      icon: PhosphorIconsFill.books,
      title: 'نص القرآن والتفسير والترجمة',
      progress: data.quranProgress,
      sizeLabel: () => AppStorage.formatBytes(
        data.isQuranReady ? data.boxSize(AppString.quranHiveBox) : 0,
      ),
      onDownload: data.downloadQuranPack,
      onDelete: deleteQuranPack,
    ),
    (_) => PackTile(
      icon: PhosphorIconsFill.heart,
      title: 'الأذكار والأدعية',
      progress: data.azkarProgress,
      sizeLabel: () => AppStorage.formatBytes(
        data.isAzkarReady ? data.boxSize(AppString.azkarHiveBox) : 0,
      ),
      onDownload: data.downloadAzkarPack,
      onDelete: deleteAzkarPack,
    ),
    (_) => PackTile(
      icon: PhosphorIconsRegular.headphones,
      title: 'صوت أذكار الصباح والمساء',
      progress: azkarAudio.progressFor(AzkarAudioRepository.morningEvening),
      sizeLabel: () => '١٣ م.ب تقريبًا',
      onDownload: () =>
          azkarAudio.download(AzkarAudioRepository.morningEvening),
      onCancel: () => azkarAudio.cancel(AzkarAudioRepository.morningEvening),
      onDelete: deleteAzkarAudio,
    ),
    (_) => PackTile(
      icon: PhosphorIconsRegular.playlist,
      title: 'صوت كل الأذكار',
      progress: azkarAudio.progressFor(AzkarAudioRepository.all),
      sizeLabel: () => AppStorage.formatBytes(azkarAudio.sizeBytes()),
      onDownload: () => azkarAudio.download(AzkarAudioRepository.all),
      onCancel: () => azkarAudio.cancel(AzkarAudioRepository.all),
      onDelete: deleteAzkarAudio,
    ),
    (_) => const DownloadSection('المصحف'),
    (_) => PackTile(
      icon: PhosphorIconsFill.bookOpen,
      title: 'تحميل المصحف كامل',
      progress: mushaf.progress,
      sizeLabel: () => AppStorage.formatBytes(mushaf.sizeBytes()),
      onDownload: downloadMushaf,
      onCancel: mushaf.cancel,
      onDelete: deleteMushaf,
    ),
    (_) => const DownloadSection('كتب الأحاديث'),
    for (final book in HadithData.hadith)
      (_) => PackTile(
        icon: PhosphorIconsRegular.bookOpen,
        title: book.name,
        progress: hadith.progressFor(book.slug),
        sizeLabel: () => '',
        asyncSize: () => hadith.sizeBytes(book.slug),
        onDownload: () => hadith.downloadBook(book.slug),
        onCancel: () => hadith.cancel(book.slug),
        onDelete: () => deleteHadithBook(book.slug, book.name),
      ),
    (_) => const DownloadSection('كتب التفسير'),
    for (final book in TafsirBooks.all)
      (_) => PackTile(
        icon: PhosphorIconsFill.bookOpenText,
        title: book.name,
        progress: tafsir.progressFor(book.id),
        sizeLabel: () => book.sizeLabel,
        onDownload: () => tafsir.downloadBook(book.id),
        onCancel: () => tafsir.cancel(book.id),
        onDelete: () => deleteTafsirBook(book.id, book.name),
      ),
    (_) => const DownloadSection('التلاوات الصوتية'),
    (_) => AudioDownloadsTile(repository: audio, onDeleteAll: deleteAllAudio),
    (_) => const DownloadSection('الأذان'),
    (_) => const AzanVoicesDownloadsTile(),
  ];

  @override
  void initState() {
    super.initState();
    refreshStatuses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.scaffold,
      appBar: GradientAppBar(
        title: 'التنزيلات',
        leadingIconColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : AppColors.primaryDark,
        titleStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryDark,
          fontWeight: FontWeight.w500,
          fontSize: 25.fontSize,
          letterSpacing: 1.2,
          fontFamily: AppFonts.kitab,
        ),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: context.contentPadding(top: 14.height, bottom: 40.height),
        itemCount: _rows.length,
        itemBuilder: (context, i) => _rows[i](context),
      ),
    );
  }
}
