import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../download/file_downloader.dart';
import '../download/storage_paths.dart';

/// One azan recording. [file] is null for the voice bundled in the app.
class AzanVoice {
  const AzanVoice(this.id, this.name, {this.file, this.fajrOnly = false});

  final String id;
  final String name;

  /// File name inside [AzanVoices.baseUrl].
  final String? file;

  /// Contains «الصلاة خير من النوم»: offered for Fajr only.
  final bool fajrOnly;

  bool get isBundled => file == null;
}

/// The azan voices: the bundled one plus recordings downloaded on demand to
/// `<docs>/azan/<id>.mp3`.
class AzanVoices extends ChangeNotifier {
  AzanVoices._();
  static final AzanVoices instance = AzanVoices._();

  /// Recordings from github.com/abodehq/Athan-MP3. Mirror them to your own
  /// repo (as with the mushaf fonts) to stop depending on that one.
  static const String baseUrl =
      'https://raw.githubusercontent.com/abodehq/Athan-MP3/master/Sounds/';

  static const String defaultId = 'default';

  static const List<AzanVoice> all = [
    AzanVoice(defaultId, 'الأذان الافتراضي'),
    AzanVoice('makkah', 'أذان الحرم المكي', file: 'Athan Makkah.mp3'),
    AzanVoice('alafasi', 'مشاري العفاسي', file: 'Athan Mishary Alafasi.mp3'),
    AzanVoice(
      'abdulbasit',
      'عبد الباسط عبد الصمد',
      file: 'Athan Abed Albase6.mp3',
    ),
    AzanVoice(
      'minshawi',
      'محمد صديق المنشاوي',
      file: 'Athan Mohammad Almenshawy.mp3',
    ),
    AzanVoice('refaat', 'محمد رفعت', file: 'Athan Mohammad Ref3at.mp3'),
    AzanVoice('nuaina', 'أحمد نعينع', file: 'Athan Ahmad Nuyne3.mp3'),
    AzanVoice('qatami', 'ناصر القطامي', file: 'Athan Nasser Alqatami.mp3'),
    AzanVoice(
      'zahrani',
      'منصور الزهراني',
      file: 'Athan Mansoor Az-Zahrani.mp3',
    ),
    AzanVoice('malki', 'حمدان المالكي', file: 'Athan Hamdan Almalki.mp3'),
    AzanVoice('deghreri', 'حمد الدغريري', file: 'Athan Hamad Deghreri.mp3'),
    AzanVoice(
      'arkani',
      'إبراهيم الأركاني',
      file: 'Athan Ibrahim Al-Arkani.mp3',
    ),
    AzanVoice(
      'hamathani',
      'ماجد الهمذاني',
      file: 'Athan Majed Al-hamathani.mp3',
    ),
    AzanVoice('khatba', 'صهيب خطبة', file: 'Athan Suhaib Khatba.mp3'),
    AzanVoice(
      'fajr_chebae',
      'أذان الفجر - مالك شيبة',
      file: 'Athan Al-fajer - Malek chebae.mp3',
      fajrOnly: true,
    ),
  ];

  /// Voices offered for the four prayers other than Fajr.
  static List<AzanVoice> get general =>
      all.where((v) => !v.fajrOnly).toList(growable: false);

  static AzanVoice byId(String? id) =>
      all.firstWhere((v) => v.id == id, orElse: () => all.first);

  static Directory get _dir => Directory('${AppStorage.root.path}/azan');

  File _fileOf(AzanVoice v) => File('${_dir.path}/${v.id}.mp3');

  final Map<String, double> _progress = {};
  final Map<String, CancelToken> _tokens = {};
  final Set<String> _failed = {};

  bool isReady(AzanVoice v) {
    if (v.isBundled) return true;
    final f = _fileOf(v);
    return f.existsSync() && f.lengthSync() > 0;
  }

  /// 0..1 while downloading, otherwise null.
  double? progressOf(AzanVoice v) => _progress[v.id];

  bool failed(AzanVoice v) => _failed.contains(v.id);

  /// What the native player is given. A voice that is not downloaded (or was
  /// deleted) falls back to the bundled azan.
  String soundFor(String? id) {
    final v = byId(id);
    try {
      if (v.isBundled || !isReady(v)) return 'raw:azan';
      return 'file:${_fileOf(v).path}';
    } on StateError {
      return 'raw:azan'; // storage not initialised in this isolate
    }
  }

  Future<bool> download(AzanVoice v) async {
    if (v.isBundled || _progress.containsKey(v.id)) return isReady(v);
    final token = _tokens[v.id] = CancelToken();
    _progress[v.id] = 0;
    _failed.remove(v.id);
    notifyListeners();
    try {
      await FileDownloader.download(
        '$baseUrl${Uri.encodeComponent(v.file!)}',
        _fileOf(v),
        cancelToken: token,
        onProgress: (received, total) {
          if (total <= 0) return;
          _progress[v.id] = received / total;
          notifyListeners();
        },
      );
      return true;
    } catch (e) {
      if (!(e is DioException && CancelToken.isCancel(e))) _failed.add(v.id);
      return false;
    } finally {
      _progress.remove(v.id);
      _tokens.remove(v.id);
      notifyListeners();
    }
  }

  void cancel(AzanVoice v) => _tokens[v.id]?.cancel();

  Future<void> delete(AzanVoice v) async {
    if (v.isBundled) return;
    final f = _fileOf(v);
    if (await f.exists()) await f.delete();
    notifyListeners();
  }

  /// Size of all downloaded voices, for the Downloads screen.
  int sizeBytes() => AppStorage.dirSize(_dir);

  int downloadedCount() => all.where((v) => !v.isBundled && isReady(v)).length;

  Future<void> deleteAll() async {
    for (final t in _tokens.values) {
      t.cancel();
    }
    if (await _dir.exists()) await _dir.delete(recursive: true);
    notifyListeners();
  }
}
