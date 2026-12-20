import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';
import '../models/workout_plan.dart';

/// Persistent SQLite storage for profile, weekly plans, workout sessions,
/// exercise-level logs, weight history, and active timer recovery state.
class LocalDatabase {
  LocalDatabase({Database? overrideDb}) : _db = overrideDb;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, 'vitality_fitness.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async => createSchema(db),
    );
    return _db!;
  }

  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT,
        age INTEGER,
        gender TEXT,
        height_cm REAL,
        weight_kg REAL,
        activity_level TEXT,
        limitations_json TEXT,
        previous_experience TEXT,
        avoid_exercises_text TEXT,
        professional_clearance_notes TEXT,
        fitness_goals_json TEXT,
        intensity TEXT,
        days_per_week INTEGER,
        preferred_duration_minutes INTEGER,
        preferred_location TEXT,
        available_equipment_json TEXT,
        onboarding_completed INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE weekly_plan (
        id INTEGER PRIMARY KEY,
        generated_at_iso TEXT,
        days_json TEXT,
        safety_banner TEXT,
        flagged_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sessions (
        session_id TEXT PRIMARY KEY,
        date_iso TEXT,
        day_index INTEGER,
        workout_title TEXT,
        started_at_ms INTEGER,
        completed_at_ms INTEGER,
        total_active_seconds INTEGER,
        total_rest_seconds INTEGER,
        planned_exercise_count INTEGER,
        completed_exercise_count INTEGER,
        skipped_exercise_count INTEGER,
        completion_percentage REAL,
        estimated_calories REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT,
        date_iso TEXT,
        started_at_ms INTEGER,
        exercise_id TEXT,
        exercise_name TEXT,
        category TEXT,
        illustration_asset TEXT,
        status TEXT,
        sets_completed INTEGER,
        reps_completed INTEGER,
        duration_seconds INTEGER,
        rest_seconds INTEGER,
        body_regions_json TEXT,
        anatomy_primary_json TEXT,
        anatomy_secondary_json TEXT,
        benefits_json TEXT,
        pain_feedback TEXT,
        estimated_calories REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT,
        weight_kg REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE active_workout_state (
        id INTEGER PRIMARY KEY,
        payload_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    try {
      final rows = await db.query(
        'app_settings',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return rows.first['value'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.execute(
      'CREATE TABLE IF NOT EXISTS app_settings (key TEXT PRIMARY KEY, value TEXT)',
    );
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserProfile?> getProfile() async {
    final db = await database;
    final rows = await db.query('user_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromDbMap(rows.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profile',
      profile.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<WeeklyPlan?> getWeeklyPlan(Map<String, Exercise> byId) async {
    final db = await database;
    final rows = await db.query('weekly_plan', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return WeeklyPlan.fromDbMap(rows.first, byId);
  }

  Future<void> saveWeeklyPlan(WeeklyPlan plan) async {
    final db = await database;
    await db.insert(
      'weekly_plan',
      plan.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveCompletedWorkout({
    required WorkoutSessionLog session,
    required List<ExerciseLogEntry> entries,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'workout_sessions',
        session.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final e in entries) {
        await txn.insert('exercise_logs', e.toDbMap());
      }
      await txn.delete('active_workout_state', where: 'id = 1');
    });
  }

  Future<List<WorkoutSessionLog>> getAllSessions() async {
    final db = await database;
    final rows = await db.query(
      'workout_sessions',
      orderBy: 'completed_at_ms DESC',
    );
    return rows.map(WorkoutSessionLog.fromDbMap).toList();
  }

  Future<List<ExerciseLogEntry>> getAllExerciseLogs() async {
    final db = await database;
    final rows = await db.query(
      'exercise_logs',
      orderBy: 'started_at_ms ASC',
    );
    return rows.map(ExerciseLogEntry.fromDbMap).toList();
  }

  Future<List<ExerciseLogEntry>> getExerciseLogsForDate(String dateIso) async {
    final db = await database;
    final rows = await db.query(
      'exercise_logs',
      where: 'date_iso = ?',
      whereArgs: [dateIso],
      orderBy: 'started_at_ms ASC',
    );
    return rows.map(ExerciseLogEntry.fromDbMap).toList();
  }

  Future<void> deleteExerciseLog(int id) async {
    final db = await database;
    await db.delete('exercise_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteSessionAndLogs(String sessionId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'exercise_logs',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      await txn.delete(
        'workout_sessions',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
    });
  }

  Future<void> resetAllTrackingHistory() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('exercise_logs');
      await txn.delete('workout_sessions');
      await txn.delete('active_workout_state');
    });
  }

  Future<void> addWeightEntry(WeightLogEntry entry) async {
    final db = await database;
    await db.insert('weight_history', entry.toDbMap());
  }

  Future<List<WeightLogEntry>> getWeightHistory() async {
    final db = await database;
    final rows = await db.query(
      'weight_history',
      orderBy: 'date_iso ASC, id ASC',
    );
    return rows.map(WeightLogEntry.fromDbMap).toList();
  }

  Future<void> saveActiveWorkoutSnapshot(Map<String, dynamic>? snapshot) async {
    final db = await database;
    if (snapshot == null) {
      await db.delete('active_workout_state', where: 'id = 1');
    } else {
      await db.insert(
        'active_workout_state',
        {'id': 1, 'payload_json': jsonEncode(snapshot)},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<Map<String, dynamic>?> getActiveWorkoutSnapshot() async {
    final db = await database;
    final rows =
        await db.query('active_workout_state', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    final raw = rows.first['payload_json'] as String?;
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<String> exportBackupJson() async {
    final profile = await getProfile();
    final sessions = await getAllSessions();
    final logs = await getAllExerciseLogs();
    final weights = await getWeightHistory();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Vyayam',
      'exportedAtIso': DateTime.now().toIso8601String(),
      'profile': profile?.toDbMap(),
      'sessions': sessions.map((e) => e.toDbMap()).toList(),
      'exerciseLogs': logs.map((e) => e.toDbMap()).toList(),
      'weightHistory': weights.map((e) => e.toDbMap()).toList(),
    });
  }

  Future<void> restoreFromBackupJson(String jsonString) async {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final db = await database;
    await db.transaction((txn) async {
      if (decoded['profile'] is Map<String, dynamic>) {
        await txn.insert(
          'user_profile',
          decoded['profile'] as Map<String, dynamic>,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      if (decoded['sessions'] is List) {
        await txn.delete('workout_sessions');
        for (final s in (decoded['sessions'] as List)) {
          await txn.insert(
            'workout_sessions',
            Map<String, dynamic>.from(s as Map),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      if (decoded['exerciseLogs'] is List) {
        await txn.delete('exercise_logs');
        for (final l in (decoded['exerciseLogs'] as List)) {
          final map = Map<String, dynamic>.from(l as Map);
          map.remove('id');
          await txn.insert('exercise_logs', map);
        }
      }
      if (decoded['weightHistory'] is List) {
        await txn.delete('weight_history');
        for (final w in (decoded['weightHistory'] as List)) {
          final map = Map<String, dynamic>.from(w as Map);
          map.remove('id');
          await txn.insert('weight_history', map);
        }
      }
    });
  }
}
