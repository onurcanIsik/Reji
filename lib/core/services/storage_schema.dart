import 'package:sqflite/sqflite.dart';

abstract final class StorageSchema {
  static const version = 7;

  static Future<void> configure(Database db) =>
      db.execute('PRAGMA foreign_keys = ON');

  static Future<void> create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE apps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        path TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        platforms TEXT NOT NULL,
        icon_path TEXT,
        font TEXT NOT NULL,
        slogan_tr TEXT NOT NULL,
        slogan_en TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_id INTEGER NOT NULL REFERENCES apps (id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        output TEXT NOT NULL,
        language TEXT NOT NULL,
        narration TEXT NOT NULL,
        note TEXT NOT NULL,
        status TEXT NOT NULL,
        duration_ms INTEGER NOT NULL DEFAULT 0,
        frame_count INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX projects_app_id ON projects (app_id)');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await upgrade(db, 1, version);
  }

  static Future<void> upgrade(Database db, int from, int to) async {
    if (from < 2) {
      await db.execute(
        'ALTER TABLE projects ADD COLUMN paused INTEGER NOT NULL DEFAULT 0',
      );
      // Drafts had no edit yet, so they go back to the production screen.
      await db.execute(
        "UPDATE projects SET status = 'recording' WHERE status = 'draft'",
      );
      await db.execute('''
        CREATE TABLE steps (
          project_id INTEGER NOT NULL REFERENCES projects (id)
            ON DELETE CASCADE,
          stage TEXT NOT NULL,
          status TEXT NOT NULL,
          detail TEXT NOT NULL,
          PRIMARY KEY (project_id, stage)
        )
      ''');
      await db.execute('''
        CREATE TABLE activity (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          project_id INTEGER NOT NULL REFERENCES projects (id)
            ON DELETE CASCADE,
          message TEXT NOT NULL,
          source TEXT,
          is_read INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL
        )
      ''');
      await db.execute(
        'CREATE INDEX activity_project_id ON activity (project_id)',
      );
    }
    if (from < 3) {
      await db.execute('ALTER TABLE projects ADD COLUMN session_id TEXT');
    }
    if (from < 4) {
      await db.execute('''
        CREATE TABLE media (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          project_id INTEGER NOT NULL REFERENCES projects (id)
            ON DELETE CASCADE,
          name TEXT NOT NULL,
          kind TEXT NOT NULL,
          path TEXT NOT NULL,
          length_ms INTEGER,
          UNIQUE (project_id, name)
        )
      ''');
    }
    if (from < 5) {
      await db.execute('''
        CREATE TABLE clips (
          project_id INTEGER NOT NULL REFERENCES projects (id)
            ON DELETE CASCADE,
          id TEXT NOT NULL,
          track TEXT NOT NULL,
          label TEXT NOT NULL,
          start_at REAL NOT NULL,
          end_at REAL NOT NULL,
          media_start REAL NOT NULL,
          background INTEGER,
          language TEXT,
          PRIMARY KEY (project_id, id)
        )
      ''');
    }
    if (from < 6) {
      await db.execute('ALTER TABLE clips ADD COLUMN media TEXT');
      await db.execute(
        'ALTER TABLE clips ADD COLUMN volume REAL NOT NULL DEFAULT 1',
      );
    }
    if (from < 7) {
      await db.execute('ALTER TABLE clips ADD COLUMN effect TEXT');
      await db.execute('''
        CREATE TABLE shots (
          project_id INTEGER NOT NULL REFERENCES projects (id)
            ON DELETE CASCADE,
          id TEXT NOT NULL,
          position REAL NOT NULL,
          language TEXT NOT NULL,
          design TEXT NOT NULL,
          PRIMARY KEY (project_id, id)
        )
      ''');
      // Store images were finished pictures before they became designs.
      await db.execute("DELETE FROM media WHERE kind = 'shot'");
    }
  }
}
