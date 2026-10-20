import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../connection/concept/end_points.dart';
import '../../connection/concept/exceptions.dart';
import '../../connection/interfaces/api_consumer.dart';
import '../../models/azkar_models.dart';
import 'azkar_repository.dart';

class AzkarRepositoryImpl implements AzkarRepository {
  final ApiConsumer dio;

  AzkarRepositoryImpl({required this.dio});

  @override
  Future<Either<ServerException, List<AzkarModel>>> azkar({
    required int azkarId,
    required String lang,
  }) async {
    try {
      return right(await _fetch(azkarId, lang));
    } on DioException catch (e) {
      return left(ServerException(e.message.toString()));
    } on ServerException catch (e) {
      return left(e);
    } catch (e) {
      return left(ServerException(e.toString()));
    }
  }

  /// Arabic text from the `ar` endpoint merged with the transliteration and
  /// English translation from the `en` endpoint (matched by item ID). If the
  /// English request fails the Arabic content is still returned.
  Future<Either<ServerException, List<AzkarModel>>> azkarBilingual(
    int azkarId,
  ) async {
    try {
      final ar = await _fetch(azkarId, 'ar');
      try {
        final en = await _fetch(azkarId, 'en');
        final byId = {for (final e in en) e.iD: e};
        for (var i = 0; i < ar.length; i++) {
          final match = byId[ar[i].iD] ?? (i < en.length ? en[i] : null);
          if (match == null) continue;
          ar[i].lANGUAGEARABICTRANSLATEDTEXT =
              match.lANGUAGEARABICTRANSLATEDTEXT;
          ar[i].tRANSLATEDTEXT = match.tRANSLATEDTEXT;
        }
      } catch (_) {
        // English is optional.
      }
      return right(ar);
    } on DioException catch (e) {
      return left(ServerException(e.message.toString()));
    } on ServerException catch (e) {
      return left(e);
    } catch (e) {
      return left(ServerException(e.toString()));
    }
  }

  Future<List<AzkarModel>> _fetch(int azkarId, String lang) async {
    final Map res = await dio.get(EndPoints.azkar(lang, azkarId));
    return [
      for (final element in List.from(res.entries.first.value))
        AzkarModel.fromJson(Map<String, dynamic>.from(element)),
    ];
  }
}
