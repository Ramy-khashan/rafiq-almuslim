import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/config/theme/light_mode.dart';
import 'package:quran_app/core/models/mushaf_layout.dart';
import 'package:quran_app/core/utils/functions/responsive.dart';
import 'package:quran_app/modules/pages/mushaf_reader/view/widgets/mushaf_text_page.dart';

void main() {
  final pages = MushafLayoutRepository.parse(
    File('assets/json/mushaf_pages.json').readAsStringSync(),
  );

  test('604 pages of at most 15 lines', () {
    expect(pages, hasLength(604));
    for (final p in pages) {
      expect(p.lines.length, lessThanOrEqualTo(15), reason: 'page ${p.page}');
    }
    expect(pages.skip(2).every((p) => p.lines.length == 15), isTrue);
  });

  test('every ayah appears, in order, with 114 surah headers', () {
    final ayahs = <(int, int)>[];
    var headers = 0;
    for (final line in pages.expand((p) => p.lines)) {
      if (line is SurahHeaderLine) headers++;
      if (line is AyahLine) {
        for (final w in line.words) {
          if (ayahs.isEmpty || ayahs.last != (w.surah, w.ayah)) {
            ayahs.add((w.surah, w.ayah));
          }
        }
      }
    }
    expect(headers, 114);
    expect(ayahs, hasLength(6236));
    expect(ayahs.first, (1, 1));
    expect(ayahs.last, (114, 6));
  });

  test('juz of a page', () {
    expect(MushafTextPage.juzOf(1), 1);
    expect(MushafTextPage.juzOf(21), 1);
    expect(MushafTextPage.juzOf(22), 2);
    expect(MushafTextPage.juzOf(604), 30);
  });

  openingPagesFitTests(pages);
}

/// Opening pages (bundled fonts) must fit every screen without overflow.
void openingPagesFitTests(List<MushafPageLayout> pages) {
  const sizes = {
    'iPad Pro 13 portrait': Size(1032, 1376),
    'iPad Pro 13 landscape': Size(1376, 1032),
    'phone portrait': Size(390, 844),
    'small phone': Size(320, 568),
  };
  for (final page in [1, 2]) {
    for (final e in sizes.entries) {
      testWidgets('page $page fits ${e.key}', (tester) async {
        await tester.runAsync(() async {
          for (final p in [1, 2]) {
            final bytes = File('assets/fonts/qcf/p$p.ttf').readAsBytesSync();
            await (FontLoader(
              'qcf_p$p',
            )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
          }
        });
        tester.view.physicalSize = e.value * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          screenUtilHandler(
            child: MaterialApp(
              theme: light(),
              home: Scaffold(
                body: SafeArea(
                  child: MushafTextPage(
                    layout: pages[page - 1],
                    family: 'qcf_p$page',
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
