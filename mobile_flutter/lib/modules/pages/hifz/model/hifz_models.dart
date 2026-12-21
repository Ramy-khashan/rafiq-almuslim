import 'dart:convert';

/// Per-ayah recitations from everyayah.com. The teacher (المعلّم) recitations
/// are slow and clear, made for children to repeat after.
enum HifzReciter {
  husaryMuallim('الحصري (المعلّم)', 'Husary_Muallim_128kbps'),
  minshawiTeacher('المنشاوي (المعلّم)', 'Minshawy_Teacher_128kbps'),
  alafasy('مشاري العفاسي', 'Alafasy_128kbps'),
  husary('الحصري (مرتّل)', 'Husary_128kbps'),
  abdulBasit('عبد الباسط (مرتّل)', 'Abdul_Basit_Murattal_192kbps');

  const HifzReciter(this.label, this.folder);

  final String label;
  final String folder;

  /// [surah] and [ayah] are 1-based.
  String url(int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${_pad(surah)}${_pad(ayah)}.mp3';

  String fileName(int surah, int ayah) => '${_pad(surah)}${_pad(ayah)}.mp3';

  static String _pad(int n) => n.toString().padLeft(3, '0');
}

/// What to repeat and how. Ayah numbers are 1-based and inclusive.
class HifzSettings {
  const HifzSettings({
    required this.from,
    required this.to,
    this.ayahRepeat = 3,
    this.rangeRepeat = 1,
    this.gapSeconds = 0,
    this.reciter = HifzReciter.husaryMuallim,
  });

  final int from;
  final int to;

  /// Times each ayah is heard before moving on.
  final int ayahRepeat;

  /// Times the whole range is heard; [continuous] (0) repeats until stopped.
  final int rangeRepeat;

  /// Pause after each recitation, giving the child time to repeat it.
  final int gapSeconds;
  final HifzReciter reciter;

  static const int continuous = 0;
  static const ayahRepeatChoices = [1, 3, 5, 7, 10, 20];
  static const rangeRepeatChoices = [1, 2, 3, 5, continuous];
  static const gapChoices = [0, 2, 5];

  bool get isContinuous => rangeRepeat == continuous;
  int get ayahCount => to - from + 1;

  HifzSettings copyWith({
    int? from,
    int? to,
    int? ayahRepeat,
    int? rangeRepeat,
    int? gapSeconds,
    HifzReciter? reciter,
  }) => HifzSettings(
    from: from ?? this.from,
    to: to ?? this.to,
    ayahRepeat: ayahRepeat ?? this.ayahRepeat,
    rangeRepeat: rangeRepeat ?? this.rangeRepeat,
    gapSeconds: gapSeconds ?? this.gapSeconds,
    reciter: reciter ?? this.reciter,
  );

  /// The choices that carry over between surahs (not the ayah range).
  String encodePrefs() => jsonEncode({
    'ayahRepeat': ayahRepeat,
    'rangeRepeat': rangeRepeat,
    'gapSeconds': gapSeconds,
    'reciter': reciter.name,
  });

  /// The whole of a surah with [ayahCount] ayahs, using saved choices.
  factory HifzSettings.forSurah(int ayahCount, String savedPrefs) {
    var s = HifzSettings(from: 1, to: ayahCount);
    try {
      final m = jsonDecode(savedPrefs) as Map<String, dynamic>;
      s = s.copyWith(
        ayahRepeat: m['ayahRepeat'] as int?,
        rangeRepeat: m['rangeRepeat'] as int?,
        gapSeconds: m['gapSeconds'] as int?,
        reciter: HifzReciter.values.asNameMap()[m['reciter']],
      );
    } catch (_) {}
    return s;
  }
}

/// One recitation in the playlist: which ayah, which repetition of it, and
/// which pass over the range (all 1-based).
class HifzStep {
  const HifzStep({
    required this.ayah,
    required this.repetition,
    required this.round,
  });

  final int ayah;
  final int repetition;
  final int round;

  @override
  bool operator ==(Object other) =>
      other is HifzStep &&
      other.ayah == ayah &&
      other.repetition == repetition &&
      other.round == round;

  @override
  int get hashCode => Object.hash(ayah, repetition, round);

  @override
  String toString() => 'HifzStep($ayah, $repetition, $round)';
}

/// The playlist in order: each ayah [HifzSettings.ayahRepeat] times, the
/// range [HifzSettings.rangeRepeat] times. A continuous plan holds one pass
/// and the player loops it.
List<HifzStep> buildHifzPlan(HifzSettings s) {
  final rounds = s.isContinuous ? 1 : s.rangeRepeat;
  return [
    for (var round = 1; round <= rounds; round++)
      for (var ayah = s.from; ayah <= s.to; ayah++)
        for (var rep = 1; rep <= s.ayahRepeat; rep++)
          HifzStep(ayah: ayah, repetition: rep, round: round),
  ];
}
