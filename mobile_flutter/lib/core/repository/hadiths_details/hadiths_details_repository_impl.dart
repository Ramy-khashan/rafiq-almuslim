import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../connection/concept/end_points.dart';
import '../../connection/concept/exceptions.dart';
import '../../connection/interfaces/api_consumer.dart';
import '../../models/hadith_models.dart';
import 'hadiths_details_repository.dart';

/// One page of hadiths plus the total number of pages reported by the API.
class HadithPage {
  final List<HadithsDetailsModel> items;
  final int totalPages;
  const HadithPage(this.items, this.totalPages);
}

class HadithsDetailsRepositoryImpl implements HadithsDetailsRepository {
  final ApiConsumer dio;

  HadithsDetailsRepositoryImpl({required this.dio});

  @override
  Future<Either<ServerException, List<HadithsDetailsModel>>> hadithsDetails({
    required String name,
    required int page,
    required int limit,
  }) async {
    final res = await hadithsPage(name: name, page: page, limit: limit);
    return res.map((p) => p.items);
  }

  Future<Either<ServerException, HadithPage>> hadithsPage({
    required String name,
    required int page,
    required int limit,
  }) async {
    try {
      final res = await dio.get(EndPoints.hadith(name, page, limit));
      final items = [
        for (final element in List.from(res["items"]))
          HadithsDetailsModel.fromJson(Map<String, dynamic>.from(element)),
      ];
      final totalPages =
          (res["pagination"]?["totalPages"] as num?)?.toInt() ?? page;
      return right(HadithPage(items, totalPages));
    } on DioException catch (e) {
      return left(ServerException(e.message.toString()));
    } on ServerException catch (e) {
      return left(e);
    } catch (e) {
      return left(ServerException(e.toString()));
    }
  }
}
