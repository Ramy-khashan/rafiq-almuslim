import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

part 'quran_models.g.dart';

@HiveType(typeId: 1)
class QuranModel extends HiveObject {
  @HiveField(0)
  final String textAr;
  @HiveField(1)
  final String textEn;
  @HiveField(2)
  final String audio;
  @HiveField(3)
  final String audioFile;
  @HiveField(4)
  final String tafser;

  QuranModel({
    required this.tafser,
    required this.audioFile,
    required this.textAr,
    required this.textEn,
    required this.audio,
  });
}

class Surah {
  int id;
  String revelationPlace;
  int revelationOrder;
  String name;
  String arabicName;
  int versesCount;
  Surah({
    required this.arabicName,
    required this.id,
    required this.name,
    required this.revelationOrder,
    required this.revelationPlace,
    required this.versesCount,
  });
  factory Surah.fromMap(Map<String, dynamic> json) => Surah(
    arabicName: json["name_arabic"],
    id: json["id"],
    name: json["name_simple"],
    revelationOrder: json["revelation_order"],
    revelationPlace: json["revelation_place"],
    versesCount: json["verses_count"],
  );
}

class QuranSurahModel {
  final int id;
  final String nameAr;
  final String nameEn;
  final String revelationType;

  QuranSurahModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.revelationType,
  });
}

class FullQuranModel {
  int id;
  String revelationPlace;
  int revelationOrder;
  String name;
  String arabicName;
  int versesCount;
  List pages;
  FullQuranModel({
    required this.arabicName,
    required this.pages,
    required this.id,
    required this.name,
    required this.revelationOrder,
    required this.revelationPlace,
    required this.versesCount,
  });
  factory FullQuranModel.fromMap(Map<String, dynamic> json) => FullQuranModel(
    arabicName: json["name_arabic"],
    id: json["id"],
    pages: json["pages"],
    name: json["name_simple"],
    revelationOrder: json["revelation_order"],
    revelationPlace: json["revelation_place"],
    versesCount: json["verses_count"],
  );
}

extension FullQuranModelLoader on FullQuranModel {
  /// Loads all 114 surahs (with their mushaf page ranges) from assets.
  /// Parsed once per process; later calls return the same list.
  static Future<List<FullQuranModel>> loadAll() =>
      _surahs ??= _load().catchError((Object e) {
        _surahs = null; // allow a retry after a failure
        throw e;
      });

  static Future<List<FullQuranModel>>? _surahs;

  static Future<List<FullQuranModel>> _load() async {
    final response = await rootBundle.loadString('assets/json/surah.json');
    final data = json.decode(response);
    return [
      for (final item in data["chapters"])
        FullQuranModel.fromMap(Map<String, dynamic>.from(item)),
    ];
  }
}
