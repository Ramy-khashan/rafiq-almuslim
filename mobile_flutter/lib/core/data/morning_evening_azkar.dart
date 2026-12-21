import '../models/azkar_models.dart';

/// Hisn al-Muslim has one "أذكار الصباح والمساء" section (category 27): the
/// morning wording, with the evening wording noted in brackets
/// ("[وإذا أمسى قال: …]") and some azkar marked for one time only. The app
/// shows it as two categories built from that section:
///
/// * morning (id 27): everything said in the morning, notes removed;
/// * evening ([eveningId]): the evening wording, without the morning-only
///   azkar, plus «أعوذ بكلمات الله التامات» (said in the evening).
class MorningEveningAzkar {
  MorningEveningAzkar._();

  static const int morningId = 27;

  /// Not a Hisn al-Muslim category: read from [morningId]'s data.
  static const int eveningId = 1027;

  /// The Hisn al-Muslim category whose data [id] shows.
  static int sourceOf(int id) => id == eveningId ? morningId : id;

  /// Item IDs said in the morning only: «مائة مرة إذا أصبح», «ثلاث مرات إذا
  /// أصبح», «إذا أصبح», and the day's istighfar (once a day, kept with the
  /// morning so it is not counted twice).
  static const _morningOnly = {93, 94, 95, 96};

  /// Said in the evening only («ثلاث مرات إذا أمسى»).
  static const _eveningOnly = {97};

  /// Evening wording from the source's notes, written out in full.
  static const _eveningText = {
    77: '((أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لاَ إِلَهَ إلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ)).',
    78: '((اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ)).',
    80: '((اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلاَئِكَتِكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلاَّ أَنْتَ وَحْدَكَ لاَ شَرِيكَ لَكَ، وَأَنَّ مُحَمَّداً عَبْدُكَ وَرَسُولُكَ)) (أربعَ مَرَّاتٍ).',
    81: '((اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لاَ شَرِيكَ لَكَ، فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ)).',
    89: '((أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ: فَتْحَهَا، وَنَصْرَهَا، وَنُورَهَا، وَبَرَكَتَهَا، وَهُدَاهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهَا وَشَرِّ مَا بَعْدَهَا)).',
    90: '((أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلاَمِ، وَعَلَى كَلِمَةِ الْإِخْلاَصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ صلى الله عليه وسلم، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ، حَنِيفاً مُسْلِماً وَمَا كَانَ مِنَ الْمُشرِكِينَ)).',
  };

  /// A bracketed note such as «[وإذا أمسى قال: …]».
  static final _note = RegExp(r'\s*\[[^\]]*\]');

  /// What category [id] shows from its source data; other categories are
  /// returned unchanged.
  static List<AzkarModel> view(int id, List<AzkarModel> source) {
    if (id == morningId) {
      return [
        for (final z in source)
          if (!_eveningOnly.contains(z.iD))
            _copy(z, text: _strip(z.aRABICTEXT)),
      ];
    }
    if (id == eveningId) {
      return [
        for (final z in source)
          if (!_morningOnly.contains(z.iD))
            if (_eveningText[z.iD] case final evening?)
              // The recording and translation are of the morning wording.
              _copy(z, text: evening, audio: '', translated: false)
            else
              _copy(z, text: _strip(z.aRABICTEXT)),
      ];
    }
    return source;
  }

  static String? _strip(String? text) => text?.replaceAll(_note, '').trim();

  static AzkarModel _copy(
    AzkarModel z, {
    required String? text,
    String? audio,
    bool translated = true,
  }) => AzkarModel(
    iD: z.iD,
    aRABICTEXT: text,
    lANGUAGEARABICTRANSLATEDTEXT: translated
        ? z.lANGUAGEARABICTRANSLATEDTEXT
        : null,
    tRANSLATEDTEXT: translated ? z.tRANSLATEDTEXT : null,
    rEPEAT: z.rEPEAT,
    text: z.text,
    aUDIO: audio ?? z.aUDIO,
  );
}
