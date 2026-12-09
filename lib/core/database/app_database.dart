import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants.dart';

class AppDatabase {
  AppDatabase({this.customPath});

  final String? customPath;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = customPath ?? p.join(await getDatabasesPath(), AppConstants.dbName);
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE ${AppConstants.grievancesTable} (
            client_local_id TEXT PRIMARY KEY,
            citizen_name TEXT NOT NULL,
            mobile_number TEXT NOT NULL,
            client_id TEXT NOT NULL,
            client_name TEXT NOT NULL,
            ward_id TEXT NOT NULL,
            ward_name TEXT NOT NULL,
            issue_category TEXT NOT NULL,
            sentiment TEXT NOT NULL,
            photo_path TEXT,
            notes TEXT NOT NULL,
            sync_status TEXT NOT NULL,
            sync_attempts INTEGER NOT NULL DEFAULT 0,
            last_error TEXT,
            created_at TEXT NOT NULL,
            synced_at TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
