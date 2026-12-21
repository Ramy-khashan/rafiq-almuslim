import '../../utils/functions/device_kind.dart';
import 'ramadan_calendar.dart';

/// The Islamic occasions the app marks. The two Eids are the festivals; the
/// others are days with a known sunnah (fasting, takbir, dua).
enum Occasion {
  hijriNewYear('رأس السنة الهجرية'),
  ashura('تاسوعاء وعاشوراء'),
  mawlid('المولد النبوي الشريف'),
  israMiraj('الإسراء والمعراج'),
  midShaban('ليلة النصف من شعبان'),
  ramadan('رمضان'),
  eidFitr('عيد الفطر'),
  dhulHijjahTen('العشر من ذي الحجة'),
  arafah('يوم عرفة'),
  eidAdha('عيد الأضحى');

  const Occasion(this.label);
  final String label;

  bool get isEid => this == eidFitr || this == eidAdha;

  /// Shown only on an emulator / simulator for now (developer review).
  bool get devOnly => this == mawlid || this == israMiraj || this == midShaban;

  /// Whether the app marks this occasion on this device.
  bool get available => !devOnly || DeviceKind.isEmulator;

  /// The occasions the app marks on this device.
  static List<Occasion> get enabled =>
      values.where((o) => o.available).toList();
}

/// One occasion on a given day.
class OccasionDay {
  const OccasionDay(this.occasion, this.day);

  final Occasion occasion;

  /// Day within the occasion (1 = first day of Eid, 9 / 10 for Tasu'a /
  /// Ashura, the day of Dhul-Hijjah for the ten).
  final int day;
}

/// A titled list of lines (sunan, how-to, duas) shown for an occasion.
class OccasionSection {
  const OccasionSection(this.title, this.lines);

  final String title;
  final List<String> lines;
}

/// Which occasion a day is, from the (user-adjusted) Hijri date, and what
/// the app shows for it. The developer preview (see [RamadanCalendar])
/// replaces today's occasion.
class IslamicOccasions {
  IslamicOccasions._();

  static const int muharram = 1;
  static const int rabiAwwal = 3;
  static const int rajab = 7;
  static const int shaban = 8;
  static const int shawwal = 10;
  static const int dhulHijjah = 12;

  /// The occasion on [date] (today by default), or null.
  static OccasionDay? on([DateTime? date]) {
    final now = DateTime.now();
    final d = date ?? now;
    final isToday =
        d.year == now.year && d.month == now.month && d.day == now.day;
    final preview = RamadanCalendar.previewOccasion;
    if (isToday && preview.isNotEmpty) {
      final o = Occasion.values.asNameMap()[preview];
      if (o == null || !o.available) return null;
      return OccasionDay(o, o == Occasion.ramadan ? RamadanCalendar.day() : 1);
    }
    return _computed(d);
  }

  /// The occasion on [d] by the calendar only (no developer preview).
  static OccasionDay? computedOn(DateTime d) => _computed(d);

  static OccasionDay? _computed(DateTime d) {
    final o = _fromCalendar(d);
    return o == null || o.occasion.available ? o : null;
  }

  static OccasionDay? _fromCalendar(DateTime d) {
    final h = RamadanCalendar.hijri(d);
    final m = h.hMonth;
    final day = h.hDay;
    if (m == muharram && day == 1) return OccasionDay(Occasion.hijriNewYear, 1);
    if (m == muharram && (day == 9 || day == 10)) {
      return OccasionDay(Occasion.ashura, day);
    }
    if (m == rabiAwwal && day == 12) return OccasionDay(Occasion.mawlid, 12);
    if (m == rajab && day == 27) return OccasionDay(Occasion.israMiraj, 27);
    if (m == shaban && day == 15) return OccasionDay(Occasion.midShaban, 15);
    if (m == RamadanCalendar.ramadanMonth) {
      return OccasionDay(Occasion.ramadan, day);
    }
    if (m == shawwal && day <= 3) return OccasionDay(Occasion.eidFitr, day);
    if (m == dhulHijjah && day <= 8) {
      return OccasionDay(Occasion.dhulHijjahTen, day);
    }
    if (m == dhulHijjah && day == 9) return OccasionDay(Occasion.arafah, 9);
    if (m == dhulHijjah && day <= 13) {
      return OccasionDay(Occasion.eidAdha, day - 9);
    }
    return null;
  }

  /// First day of each coming occasion within a year, soonest first.
  static List<(Occasion, DateTime)> upcoming([DateTime? from]) {
    final start = from ?? DateTime.now();
    final today = DateTime(start.year, start.month, start.day);
    final seen = <Occasion>{};
    final out = <(Occasion, DateTime)>[];
    Occasion? previous = _computed(today)?.occasion;
    for (var i = 1; i <= 360 && seen.length < Occasion.enabled.length; i++) {
      final day = today.add(Duration(days: i));
      final o = _computed(day)?.occasion;
      if (o != null && o != previous && seen.add(o)) out.add((o, day));
      previous = o;
    }
    return out;
  }

  // ── Content ───────────────────────────────────────────────────────────────

  /// Verse for the home page and splash on [o] (null: the usual one).
  static String? verse(Occasion? o) => switch (o) {
    Occasion.ramadan => 'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ',
    Occasion.eidFitr => 'وَلِتُكَبِّرُوا اللَّهَ عَلَىٰ مَا هَدَاكُمْ',
    Occasion.eidAdha => 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
    Occasion.arafah || Occasion.dhulHijjahTen =>
      'وَيَذْكُرُوا اسْمَ اللَّهِ فِي أَيَّامٍ مَّعْلُومَاتٍ',
    Occasion.mawlid => 'وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِّلْعَالَمِينَ',
    Occasion.israMiraj => 'سُبْحَانَ الَّذِي أَسْرَىٰ بِعَبْدِهِ لَيْلًا',
    Occasion.midShaban =>
      'فَلَنُوَلِّيَنَّكَ قِبْلَةً تَرْضَاهَا',
    _ => null,
  };

  /// اللهم صلِّ على محمد... (the Ibrahimi salah, Bukhari).
  static const String salahIbrahimiyya =
      'اللهم صلِّ على محمد وعلى آل محمد، كما صلّيت على إبراهيم وعلى آل إبراهيم، '
      'إنك حميد مجيد. اللهم بارك على محمد وعلى آل محمد، كما باركت على إبراهيم '
      'وعلى آل إبراهيم، إنك حميد مجيد';

  static const String takbir =
      'اللهُ أكبرُ، اللهُ أكبرُ، اللهُ أكبرُ، لا إلهَ إلا اللهُ، '
      'اللهُ أكبرُ، اللهُ أكبرُ، وللهِ الحمدُ';

  static const String takbirLong =
      'اللهُ أكبرُ كبيرًا، والحمدُ للهِ كثيرًا، وسبحانَ اللهِ بكرةً وأصيلًا، '
      'لا إلهَ إلا اللهُ وحدَه، صدقَ وعدَه، ونصرَ عبدَه، وأعزَّ جندَه، '
      'وهزمَ الأحزابَ وحدَه';

  static String greeting(Occasion o, [int? hijriYear]) => switch (o) {
    Occasion.eidFitr || Occasion.eidAdha =>
      'تقبّل الله منا ومنكم، وكل عام وأنتم بخير 🌙\nعيد ${o.label} مبارك',
    Occasion.ramadan => 'رمضان كريم، تقبّل الله منا ومنكم الصيام والقيام',
    Occasion.arafah => 'يوم عرفة، خير يوم طلعت فيه الشمس من أيام السنة',
    Occasion.dhulHijjahTen => 'أفضل أيام الدنيا: العشر من ذي الحجة',
    Occasion.ashura => 'يوم نجّى الله فيه موسى عليه السلام',
    Occasion.mawlid =>
      'ذكرى مولد الحبيب ﷺ، اللهم صلِّ وسلّم وبارك على سيدنا محمد',
    Occasion.israMiraj =>
      'ذكرى الإسراء والمعراج، الرحلة التي فُرضت فيها الصلاة',
    Occasion.midShaban =>
      'ليلة النصف من شعبان، ليلة مغفرة وذكرى تحويل القبلة',
    Occasion.hijriNewYear =>
      'كل عام وأنتم بخير، عام هجري جديد${hijriYear == null ? '' : ' $hijriYear'}',
  };

  /// The hadith or verse that frames the occasion.
  static String virtue(Occasion o) => switch (o) {
    Occasion.eidFitr ||
    Occasion.eidAdha => '«إنّ لكل قوم عيدًا، وهذا عيدنا» متفق عليه',
    Occasion.ramadan => '﴿شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ﴾',
    Occasion.arafah =>
      '«صيام يوم عرفة أحتسب على الله أن يكفّر السنة التي قبله والسنة التي بعده» رواه مسلم',
    Occasion.dhulHijjahTen =>
      '«ما من أيامٍ العملُ الصالح فيهن أحبُّ إلى الله من هذه الأيام العشر» رواه البخاري',
    Occasion.ashura =>
      '«صيام يوم عاشوراء أحتسب على الله أن يكفّر السنة التي قبله» رواه مسلم',
    Occasion.mawlid =>
      'سُئل ﷺ عن صوم يوم الاثنين فقال: «ذاك يومٌ وُلدتُ فيه، ويومٌ بُعثتُ فيه» رواه مسلم',
    Occasion.israMiraj =>
      '﴿سُبْحَانَ الَّذِي أَسْرَىٰ بِعَبْدِهِ لَيْلًا مِّنَ الْمَسْجِدِ الْحَرَامِ إِلَى الْمَسْجِدِ الْأَقْصَى الَّذِي بَارَكْنَا حَوْلَهُ﴾',
    Occasion.midShaban =>
      '«إن الله ليطّلع في ليلة النصف من شعبان فيغفر لجميع خلقه إلا لمشركٍ أو مشاحن» رواه ابن ماجه',
    Occasion.hijriNewYear =>
      '«أفضل الصيام بعد رمضان شهر الله المحرّم» رواه مسلم',
  };

  /// What to do and say on the occasion.
  static List<OccasionSection> sections(Occasion o) => switch (o) {
    Occasion.eidFitr || Occasion.eidAdha => [
      const OccasionSection('صلاة العيد', [
        'ركعتان بلا أذان ولا إقامة، وقتها بعد ارتفاع الشمس قيد رمح (حوالي ربع ساعة بعد الشروق).',
        'في الركعة الأولى سبع تكبيرات بعد تكبيرة الإحرام، وفي الثانية خمس تكبيرات قبل القراءة.',
        'يُستحب قراءة «سبّح» و«الغاشية»، أو «ق» و«اقتربت».',
        'ثم الخطبة بعد الصلاة، ويُستحب حضورها.',
      ]),
      OccasionSection('سنن العيد', [
        'الاغتسال والتطيّب ولبس أحسن الثياب.',
        if (o == Occasion.eidFitr)
          'أكل تمرات وترًا قبل الخروج لصلاة عيد الفطر.'
        else
          'تأخير الأكل في الأضحى حتى يأكل من أضحيته.',
        'التكبير من البيت حتى المصلّى.',
        'الذهاب للصلاة من طريق والرجوع من طريق آخر.',
        'التهنئة: «تقبّل الله منا ومنكم».',
        'صلة الأرحام وإدخال السرور على الأهل والأطفال.',
      ]),
      if (o == Occasion.eidFitr)
        const OccasionSection('زكاة الفطر', [
          'واجبة على كل مسلم يملك قوت يومه، عنه وعمّن يعول.',
          'مقدارها صاع من غالب قوت البلد، وتعلن دار الإفتاء قيمتها النقدية كل عام.',
          'تُخرج قبل صلاة العيد، ويجوز إخراجها قبل العيد بيوم أو يومين.',
        ])
      else
        const OccasionSection('الأضحية', [
          'وقتها من بعد صلاة العيد إلى غروب شمس اليوم الثالث عشر من ذي الحجة.',
          'يقول عند الذبح: «بسم الله والله أكبر، اللهم هذا منك ولك».',
          'يُستحب تقسيمها: ثلث لأهل البيت، وثلث هدية، وثلث صدقة.',
        ]),
      OccasionSection('التكبير', [
        takbir,
        takbirLong,
        if (o == Occasion.eidFitr)
          'يبدأ من غروب شمس آخر يوم من رمضان حتى صلاة العيد.'
        else
          'مطلق من أول ذي الحجة، ومقيّد بعد الصلوات من فجر يوم عرفة إلى عصر آخر أيام التشريق.',
      ]),
    ],
    Occasion.arafah => const [
      OccasionSection('في هذا اليوم', [
        'صيام يوم عرفة لغير الحاج.',
        'الإكثار من الدعاء والذكر، خاصة من العصر حتى المغرب.',
        'التكبير المقيّد بعد الصلوات يبدأ من فجر اليوم.',
      ]),
      OccasionSection('خير الدعاء', [
        '«خير الدعاء دعاء يوم عرفة، وخير ما قلت أنا والنبيون من قبلي: '
            'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير» رواه الترمذي',
      ]),
    ],
    Occasion.dhulHijjahTen => const [
      OccasionSection('اغتنم العشر', [
        'الإكثار من التكبير والتهليل والتحميد.',
        'صيام ما تيسّر منها، وآكدها يوم عرفة.',
        'من نوى الأضحية لا يأخذ من شعره ولا أظفاره حتى يضحّي. رواه مسلم',
        'الصدقة وقراءة القرآن وصلة الرحم.',
      ]),
      OccasionSection('التكبير المطلق', [takbir]),
    ],
    Occasion.ashura => const [
      OccasionSection('السنّة', [
        'صيام يوم عاشوراء (العاشر من المحرّم).',
        'ويُستحب صيام التاسع معه: «لئن بقيت إلى قابل لأصومنّ التاسع» رواه مسلم',
      ]),
    ],
    Occasion.hijriNewYear => const [
      OccasionSection('مع بداية العام', [
        'محاسبة النفس على ما مضى، وتجديد النية لعام جديد من الطاعة.',
        'الإكثار من صيام شهر المحرّم، وآكده عاشوراء.',
      ]),
    ],
    Occasion.mawlid => const [
      OccasionSection('في ذكرى المولد', [
        'المشهور أنه ﷺ وُلد يوم الاثنين الثاني عشر من ربيع الأول عام الفيل.',
        'الإكثار من الصلاة على النبي ﷺ: «من صلّى عليّ صلاةً صلّى الله عليه بها عشرًا» رواه مسلم',
        'قراءة سيرته وشمائله، وحكايتها للأطفال ليحبّوه ويقتدوا به.',
        'الاقتداء بأخلاقه: الرحمة والصدق وحسن المعاملة وصلة الرحم.',
        'صيام يوم الاثنين من كل أسبوع، فهو يوم مولده ﷺ.',
      ]),
      OccasionSection('الصلاة الإبراهيمية', [
        salahIbrahimiyya,
        'رواه البخاري، وهي أفضل صيغ الصلاة على النبي ﷺ.',
      ]),
    ],
    Occasion.israMiraj => const [
      OccasionSection('من دروس الرحلة', [
        'فيها فُرضت الصلوات الخمس، فحافظ عليها في أوقاتها.',
        'المسجد الأقصى أولى القبلتين وثالث الحرمين الشريفين.',
        'جاءت بعد عام الحزن تسريةً عن النبي ﷺ: فإن مع العسر يسرًا.',
        'تصديق أبي بكر رضي الله عنه، فسُمّي «الصدّيق».',
      ]),
      OccasionSection('عن التاريخ', [
        'تُحيي مصر ذكراها ليلة السابع والعشرين من رجب، وهو القول المشهور، '
            'وفي تحديد تاريخها خلاف بين العلماء.',
      ]),
    ],
    Occasion.midShaban => const [
      OccasionSection('في هذه الليلة', [
        'الإكثار من الدعاء والاستغفار وقيام ما تيسّر من الليل.',
        'سلامة الصدر: صالح من خاصمته، فالمشاحن لا يُغفر له حتى يصطلحا.',
        'صيام يوم الخامس عشر، وهو من الأيام البيض (١٣ و١٤ و١٥ من كل شهر).',
      ]),
      OccasionSection('تحويل القبلة', [
        'في المشهور حُوّلت القبلة من بيت المقدس إلى الكعبة في منتصف شعبان: '
            '﴿فَوَلِّ وَجْهَكَ شَطْرَ الْمَسْجِدِ الْحَرَامِ﴾.',
      ]),
      OccasionSection('شهر شعبان', [
        'كان ﷺ يصوم أكثر شعبان، وقال: «ذلك شهرٌ يغفل الناس عنه بين رجب ورمضان، '
            'وهو شهرٌ تُرفع فيه الأعمال إلى رب العالمين» رواه النسائي',
        'استعد لرمضان: اقضِ ما عليك من صيام، وابدأ وردك من القرآن.',
      ]),
    ],
    Occasion.ramadan => const [],
  };
}
