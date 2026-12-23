import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_strings.dart';
import '../failure.dart';
import 'i_storage_service.dart';
import 'storage_schema.dart';

final storageServiceProvider = Provider<IStorageService>((ref) {
  final storage = StorageService();
  ref.onDispose(storage.close);
  return storage;
});

class StorageService implements IStorageService {
  StorageService({this._factory, this._path});

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _database;

  @override
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    try {
      final path =
          _path ??
          p.join((await getApplicationSupportDirectory()).path, 'reji.db');
      return await (_factory ?? databaseFactory).openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: StorageSchema.version,
          onConfigure: StorageSchema.configure,
          onCreate: StorageSchema.create,
          onUpgrade: StorageSchema.upgrade,
        ),
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  @override
  Future<String?> keepIcon(String? source) async {
    if (source == null) return null;
    try {
      final support = await getApplicationSupportDirectory();
      final folder = Directory(p.join(support.path, 'icons'));
      await folder.create(recursive: true);
      final name = '${DateTime.now().microsecondsSinceEpoch}';
      final target = p.join(folder.path, '$name${p.extension(source)}');
      return (await File(source).copy(target)).path;
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> dropIcon(String? path) async {
    if (path == null) return;
    try {
      await File(path).delete();
    } on FileSystemException {
      return;
    }
  }

  Future<void> close() async => (await _database)?.close();
}

extension StorageRun on IStorageService {
  Future<Either<Failure, T>> run<T>(
    Future<T> Function(Database db) action,
  ) async {
    try {
      return Right(await action(await database));
    } on Exception {
      return const Left(StorageFailure(AppStrings.storageFailed));
    }
  }
}
