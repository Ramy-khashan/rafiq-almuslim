import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:quran_app/core/utils/functions/hive_init.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('a list survives a restart and reads back typed via readList', () async {
    var box = await Hive.openBox('b');
    await box.put('names', <String>['a', 'b', 'c']);
    await box.close();

    // "Restart": reopen the untyped box from disk.
    box = await Hive.openBox('b');
    final raw = box.get('names');
    expect(raw, isA<List<dynamic>>());

    final list = HiveInit.readList<String>(box, 'names');
    expect(list, ['a', 'b', 'c']);
    expect(list, isA<List<String>>());
  });

  test(
    'readList returns null for absent keys, non-lists and mixed lists',
    () async {
      final box = await Hive.openBox('c');
      await box.put('scalar', 5);
      await box.put('mixed', <Object>['a', 1]);
      expect(HiveInit.readList<String>(box, 'missing'), isNull);
      expect(HiveInit.readList<String>(box, 'scalar'), isNull);
      expect(HiveInit.readList<String>(box, 'mixed'), isNull);
      expect(HiveInit.readList<Object>(box, 'mixed'), ['a', 1]);
    },
  );
}
