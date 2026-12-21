import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/data/morning_evening_azkar.dart';
import 'package:quran_app/core/models/azkar_models.dart';
import 'package:quran_app/core/repository/tafsir/tafsir_repository.dart';
import 'package:quran_app/core/services/notification/notification_router.dart';
import 'package:quran_app/core/utils/functions/tafsir_text.dart';
import 'package:quran_app/core/utils/functions/zikr_repeat.dart';
import 'package:quran_app/modules/pages/hifz/model/hifz_models.dart';

void main() {
  group('buildHifzPlan', () {
    test('repeats each ayah, then the range', () {
      final plan = buildHifzPlan(
        const HifzSettings(from: 2, to: 3, ayahRepeat: 2, rangeRepeat: 2),
      );
      expect(plan, const [
        HifzStep(ayah: 2, repetition: 1, round: 1),
        HifzStep(ayah: 2, repetition: 2, round: 1),
        HifzStep(ayah: 3, repetition: 1, round: 1),
        HifzStep(ayah: 3, repetition: 2, round: 1),
        HifzStep(ayah: 2, repetition: 1, round: 2),
        HifzStep(ayah: 2, repetition: 2, round: 2),
        HifzStep(ayah: 3, repetition: 1, round: 2),
        HifzStep(ayah: 3, repetition: 2, round: 2),
      ]);
    });

    test('continuous holds one pass (the player loops it)', () {
      final plan = buildHifzPlan(
        const HifzSettings(
          from: 1,
          to: 7,
          ayahRepeat: 3,
          rangeRepeat: HifzSettings.continuous,
        ),
      );
      expect(plan.length, 21);
      expect(plan.every((s) => s.round == 1), isTrue);
    });

    test('a single ayah once is one step', () {
      expect(
        buildHifzPlan(
          const HifzSettings(from: 5, to: 5, ayahRepeat: 1, rangeRepeat: 1),
        ),
        const [HifzStep(ayah: 5, repetition: 1, round: 1)],
      );
    });

    test('saved choices carry over, range is the whole surah', () {
      const saved = HifzSettings(
        from: 3,
        to: 4,
        ayahRepeat: 7,
        rangeRepeat: 0,
        gapSeconds: 5,
        reciter: HifzReciter.minshawiTeacher,
      );
      final s = HifzSettings.forSurah(286, saved.encodePrefs());
      expect((s.from, s.to), (1, 286));
      expect(s.ayahRepeat, 7);
      expect(s.isContinuous, isTrue);
      expect(s.gapSeconds, 5);
      expect(s.reciter, HifzReciter.minshawiTeacher);
      expect(HifzSettings.forSurah(7, 'not json').ayahRepeat, 3);
    });

    test('everyayah URL is zero padded', () {
      expect(
        HifzReciter.husaryMuallim.url(2, 255),
        'https://everyayah.com/data/Husary_Muallim_128kbps/002255.mp3',
      );
    });
  });

  group('parseTafsirHtml', () {
    test('keeps bold passages and line breaks, decodes entities', () {
      final runs = parseTafsirHtml(
        'قال &quot;النبي&quot; <strong>«الحديث»</strong> أي<br />\rغير تام',
      );
      expect(runs, const [
        TafsirRun('قال "النبي" '),
        TafsirRun('«الحديث»', bold: true),
        TafsirRun(' أي\nغير تام'),
      ]);
    });

    test('collapses blank lines and trims', () {
      expect(tafsirPlainText('<p>أ</p><br/><br/><br/><br/>ب<br />'), 'أ\n\nب');
    });

    test('quoted ayah spans are bold, other spans are not', () {
      expect(
        parseTafsirHtml(
          'قوله: <span class="book-ayah text-primary">﴿الله لا إله إلا هو﴾</span> '
          '<span class="x">أي</span> كذا',
        ),
        const [
          TafsirRun('قوله: '),
          TafsirRun('﴿الله لا إله إلا هو﴾', bold: true),
          TafsirRun(' أي كذا'),
        ],
      );
    });

    test('empty input gives nothing', () {
      expect(parseTafsirHtml(''), isEmpty);
      expect(parseTafsirHtml('<br />'), isEmpty);
    });
  });

  test('parseTafsirDump maps surah:ayah to joined content', () {
    final dump = {
      'ayahs': [
        {
          'surah': 1,
          'ayah': 1,
          'content': [
            {'text': 'أول'},
            {'text': 'ثان'},
          ],
        },
        {'surah': 1, 'ayah': 2, 'content': []},
      ],
    };
    final out = TafsirRepository.parseTafsirDump(
      gzip.encode(utf8.encode(jsonEncode(dump))),
    );
    expect(out, {'1:1': 'أول<br /><br />ثان', '1:2': ''});
  });

  group('NotificationPayload', () {
    test('round trips', () {
      const p = NotificationPayload(
        kind: NotificationKind.kahf,
        title: 'تذكير سورة الكهف',
        body: 'لا تنسَ قراءة سورة الكهف',
      );
      final back = NotificationPayload.decode(p.encode())!;
      expect(back.kind, p.kind);
      expect(back.title, p.title);
      expect(back.body, p.body);
    });

    test('ignores missing or foreign payloads', () {
      expect(NotificationPayload.decode(null), isNull);
      expect(NotificationPayload.decode(''), isNull);
      expect(NotificationPayload.decode('{"type":"x"}'), isNull);
      expect(NotificationPayload.decode('not json'), isNull);
    });
  });

  group('zikrRepeat', () {
    test('a count stated after the zikr wins over REPEAT 1', () {
      expect(
        zikrRepeat(
          1,
          '((حَسْبِيَ اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ)) (سَبْعَ مَرّاتٍ).',
        ),
        7,
      );
      expect(zikrRepeat(1, '((الله أكبر)) (ثلاث مرات).'), 3);
    });

    test('REPEAT above 1 is kept', () {
      expect(zikrRepeat(100, '((سبحان الله وبحمده)) (مائة مرة).'), 100);
    });

    test('a count inside the quoted hadith is not an instruction', () {
      expect(zikrRepeat(1, 'قال: ((وإني لأستغفر الله في اليوم مائة مرة)).'), 1);
      expect(zikrRepeat(null, null), 1);
      expect(zikrRepeat(0, '((ذكر))'), 1);
    });
  });

  group('MorningEveningAzkar', () {
    AzkarModel z(int id, String text) => AzkarModel(
      iD: id,
      aRABICTEXT: text,
      rEPEAT: 1,
      aUDIO: 'https://x/$id.mp3',
      tRANSLATEDTEXT: 'en $id',
    );
    final source = [
      z(75, 'آية الكرسي'),
      z(
        77,
        '((أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ)). [ وإذا أمسى قال: أمسينا]',
      ),
      z(93, '((لا إله إلا الله)) (مائة مرة إذا أصبح).'),
      z(96, '((أستغفر الله وأتوب إليه)) (مائة مرة في اليوم).'),
      z(97, '((أعوذ بكلمات الله التامات)) (ثلاث مرات إذا أمسى).'),
    ];

    test('morning drops the evening-only zikr and the notes', () {
      final m = MorningEveningAzkar.view(MorningEveningAzkar.morningId, source);
      expect(m.map((e) => e.iD), [75, 77, 93, 96]);
      expect(m[1].aRABICTEXT, '((أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ)).');
      expect(m[1].aUDIO, 'https://x/77.mp3');
    });

    test('evening uses the evening wording, without morning-only azkar', () {
      final e = MorningEveningAzkar.view(MorningEveningAzkar.eveningId, source);
      expect(e.map((e) => e.iD), [75, 77, 97]);
      expect(e[1].aRABICTEXT, startsWith('((أَمْسَيْنَا وَأَمْسَى'));
      // The recording and translation are of the morning wording.
      expect(e[1].aUDIO, '');
      expect(e[1].tRANSLATEDTEXT, isNull);
      expect(e[0].aUDIO, 'https://x/75.mp3');
    });

    test('other categories are unchanged and evening reads category 27', () {
      expect(MorningEveningAzkar.view(28, source), same(source));
      expect(MorningEveningAzkar.sourceOf(MorningEveningAzkar.eveningId), 27);
      expect(MorningEveningAzkar.sourceOf(28), 28);
    });
  });
}
