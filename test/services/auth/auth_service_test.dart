import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/failure.dart';
import 'package:reji/services/auth/auth_service.dart';
import 'package:reji/services/auth/i_auth_service.dart';

class _BrokenStorage extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw PlatformException(code: 'locked', message: 'Keychain is locked');
}

void main() {
  late IAuthService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    service = const AuthService();
  });

  test('returns none when no key is stored', () async {
    expect(await service.getApiKey(), Right<Failure, Option<String>>(none()));
  });

  test('saves a trimmed key and reads it back', () async {
    expect((await service.saveApiKey(' key ')).isRight(), isTrue);
    expect(
      await service.getApiKey(),
      Right<Failure, Option<String>>(some('key')),
    );
  });

  test('rejects an empty key', () async {
    expect(
      await service.saveApiKey('  '),
      const Left<Failure, Unit>(ValidationFailure('API key cannot be empty.')),
    );
  });

  test('deletes the stored key', () async {
    await service.saveApiKey('key');
    await service.deleteApiKey();
    expect(await service.getApiKey(), Right<Failure, Option<String>>(none()));
  });

  test('maps storage errors to StorageFailure', () async {
    final result = await AuthService(storage: _BrokenStorage()).getApiKey();
    expect(
      result,
      const Left<Failure, Option<String>>(StorageFailure('Keychain is locked')),
    );
  });
}
