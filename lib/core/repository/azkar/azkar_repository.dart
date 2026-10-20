import 'package:dartz/dartz.dart';

import '../../models/azkar_models.dart';

import '../../connection/concept/exceptions.dart';

abstract class AzkarRepository {
  Future<Either<ServerException, List<AzkarModel>>> azkar({
    required int azkarId,
    required String lang,
  });
}
