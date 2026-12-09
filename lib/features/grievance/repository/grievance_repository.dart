import 'package:sqflite/sqflite.dart';

import '../../../core/constants.dart';
import '../../../core/database/app_database.dart';
import '../models/grievance.dart';

class GrievanceRepository {
  const GrievanceRepository({required this.appDatabase});

  final AppDatabase appDatabase;

  Future<List<Grievance>> getAll() async {
    final db = await appDatabase.database;
    final rows = await db.query(
      AppConstants.grievancesTable,
      orderBy: 'created_at DESC',
    );
    return rows.map(Grievance.fromDb).toList(growable: false);
  }

  Future<List<Grievance>> getPending() async {
    final db = await appDatabase.database;
    final rows = await db.query(
      AppConstants.grievancesTable,
      where: 'sync_status != ?',
      whereArgs: [GrievanceSyncStatus.synced.value],
      orderBy: 'created_at ASC',
    );
    return rows.map(Grievance.fromDb).toList(growable: false);
  }

  Future<void> save(Grievance grievance) async {
    final db = await appDatabase.database;
    await db.insert(
      AppConstants.grievancesTable,
      grievance.toDb(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> markSynced(String id) async {
    final db = await appDatabase.database;
    await db.update(
      AppConstants.grievancesTable,
      {
        'sync_status': GrievanceSyncStatus.synced.value,
        'last_error': null,
        'synced_at': DateTime.now().toIso8601String(),
      },
      where: 'client_local_id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markFailed(String id, String error, int attempts) async {
    final db = await appDatabase.database;
    await db.update(
      AppConstants.grievancesTable,
      {
        'sync_status': GrievanceSyncStatus.failed.value,
        'sync_attempts': attempts,
        'last_error': error,
      },
      where: 'client_local_id = ?',
      whereArgs: [id],
    );
  }
}
