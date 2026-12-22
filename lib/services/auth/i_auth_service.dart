import 'package:dartz/dartz.dart';

import '../../core/failure.dart';

abstract interface class IAuthService {
  Future<Either<Failure, Unit>> saveApiKey(String apiKey);

  Future<Either<Failure, Option<String>>> getApiKey();

  Future<Either<Failure, Unit>> deleteApiKey();
}
