import 'package:sqflite/sqflite.dart';

abstract interface class IStorageService {
  Future<Database> get database;

  /// Copies an icon next to the database and returns the new path, so it stays
  /// when the project folder moves.
  Future<String?> keepIcon(String? source);

  Future<void> dropIcon(String? path);
}
