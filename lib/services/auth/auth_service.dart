import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/failure.dart';
import 'i_auth_service.dart';

class AuthService implements IAuthService {
  // The data protection keychain requires a development certificate on macOS.
  const AuthService({
    this._storage = const FlutterSecureStorage(
      mOptions: MacOsOptions(usesDataProtectionKeychain: false),
    ),
  });

  static const _apiKeyName = 'claude_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<Either<Failure, Unit>> saveApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('API key cannot be empty.'));
    }
    return _guard(() async {
      await _storage.write(key: _apiKeyName, value: trimmed);
      return unit;
    });
  }

  @override
  Future<Either<Failure, Option<String>>> getApiKey() =>
      _guard(() async => optionOf(await _storage.read(key: _apiKeyName)));

  @override
  Future<Either<Failure, Unit>> deleteApiKey() => _guard(() async {
    await _storage.delete(key: _apiKeyName);
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on PlatformException catch (e) {
      return Left(StorageFailure(e.message ?? e.code));
    }
  }
}
