import 'package:dartz/dartz.dart';

import '../../models/hadith_models.dart';

import '../../connection/concept/exceptions.dart';

abstract class HadithsDetailsRepository {
  Future<Either<ServerException, List<HadithsDetailsModel>>> hadithsDetails({
    required String name,
    required int page,
    required int limit,
  });
}
