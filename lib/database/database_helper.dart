import 'dart:developer' as developer;
import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// 🗄️ DatabaseHelper — Singleton SQLite manager for AAKAR app
///
/// Provides low-level async access to `app_database.db`.
/// All SQL operations use parameterized queries to prevent injection.
/// The database is stored in the app's documents directory via path_provider.
class DatabaseHelper {
  // ─── Singleton Setup ────────────────────────────────────────────────────────

  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;

  static Database? _database;

  // ─── Constants ──────────────────────────────────────────────────────────────

  static const String dbName = 'app_database.db';
  static const int dbVersion = 2; // v2: admin role + emotion_logs table
  static const String usersTable = 'users';
  static const String emotionLogsTable = 'emotion_logs';
  static const String gameProgressTable = 'game_progress';

  // Admin credentials (seeded on first launch)
  static const String _adminEmail = 'admin@app.com';
  static const String _adminPassword = 'admin@123';
  static const String _adminName = 'System Admin';

  // ─── Database Access ────────────────────────────────────────────────────────

  /// Returns the open [Database], initialising it on first call.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialises the SQLite database at the app-documents path.
  Future<Database> _initDatabase() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docsDir.path, dbName);

      developer.log('📂 DB path: $dbPath', name: 'DatabaseHelper');

      return await openDatabase(
        dbPath,
        version: dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      developer.log('❌ DB init error: $e', name: 'DatabaseHelper');
      rethrow;
    }
  }

  // ─── Schema Creation ────────────────────────────────────────────────────────

  /// Called once when the database is first created on the device.
  Future<void> _onCreate(Database db, int version) async {
    await _createUsersTable(db);
    await _createEmotionLogsTable(db);
    await _createGameProgressTable(db);
    await _seedAdminUser(db);
    developer.log('✅ Tables created + admin seeded', name: 'DatabaseHelper');
  }

  /// Called when the database version increases (v1 → v2).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    developer.log(
        '⬆️ DB upgrade: v$oldVersion → v$newVersion', name: 'DatabaseHelper');

    if (oldVersion < 2) {
      // v1→v2: Re-create users table with admin role support + add emotion_logs
      // We use a migration approach: rename old table, copy data, drop old
      await db.execute(
          'ALTER TABLE $usersTable RENAME TO ${usersTable}_old');
      await _createUsersTable(db);
      // Copy existing users (all old roles are still valid)
      await db.execute('''
        INSERT INTO $usersTable (id, name, email, password, role, created_at)
        SELECT id, name, email, password, role, created_at
        FROM ${usersTable}_old
      ''');
      await db.execute('DROP TABLE IF EXISTS ${usersTable}_old');

      // Create emotion_logs table if not exists
      await _createEmotionLogsTable(db);

      // Create game_progress table if not exists
      await _createGameProgressTable(db);

      // Seed admin if not already present
      await _seedAdminUser(db);
      developer.log('✅ v1→v2 migration done', name: 'DatabaseHelper');
    }
  }

  /// Creates the `users` table — includes 'admin' in the role constraint.
  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $usersTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL,
        email      TEXT    UNIQUE NOT NULL,
        password   TEXT    NOT NULL,
        role       TEXT    NOT NULL
                           CHECK(role IN ('child','parent','teacher','therapist','admin')),
        created_at TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  /// Creates the `emotion_logs` table for admin monitoring.
  Future<void> _createEmotionLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $emotionLogsTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id   INTEGER NOT NULL,
        child_name TEXT    NOT NULL,
        emotion    TEXT    NOT NULL,
        confidence REAL    NOT NULL DEFAULT 0.0,
        timestamp  TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (child_id) REFERENCES $usersTable(id) ON DELETE CASCADE
      )
    ''');
  }

  /// Creates the `game_progress` table for tracking game sessions.
  Future<void> _createGameProgressTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $gameProgressTable (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id         INTEGER NOT NULL,
        game_name       TEXT    NOT NULL,
        level           TEXT    NOT NULL CHECK(level IN ('basic','advance')),
        score           INTEGER NOT NULL DEFAULT 0,
        accuracy        REAL    NOT NULL DEFAULT 0.0,
        completion_time INTEGER NOT NULL DEFAULT 0,
        created_at      TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES $usersTable(id) ON DELETE CASCADE
      )
    ''');
  }

  /// Seeds the admin account if no admin exists yet.
  Future<void> _seedAdminUser(Database db) async {
    final existing = await db.query(
      usersTable,
      where: 'role = ?',
      whereArgs: ['admin'],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      developer.log('ℹ️ Admin already exists — skip seed', name: 'DatabaseHelper');
      return;
    }

    final salt = BCrypt.gensalt();
    final hashedPassword = BCrypt.hashpw(_adminPassword, salt);

    await db.insert(usersTable, {
      'name': _adminName,
      'email': _adminEmail,
      'password': hashedPassword,
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    });
    developer.log('✅ Admin account seeded: $_adminEmail', name: 'DatabaseHelper');
  }

  // ─── CRUD — Users ────────────────────────────────────────────────────────────

  /// Inserts a user row. Throws on duplicate email (UNIQUE constraint).
  Future<int> insertUser(Map<String, dynamic> userData) async {
    final db = await database;
    return await db.insert(
      usersTable,
      userData,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }

  /// Fetches a single user row by [email] (case-insensitive), or null.
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final results = await db.query(
      usersTable,
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  /// Fetches a single user row by [id], or null.
  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      usersTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  /// Returns true if [email] is already registered.
  Future<bool> emailExists(String email) async {
    final row = await getUserByEmail(email);
    return row != null;
  }

  // ─── Admin Queries — Users ───────────────────────────────────────────────────

  /// Returns all non-admin users, newest first.
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query(
      usersTable,
      where: 'role != ?',
      whereArgs: ['admin'],
      orderBy: 'created_at DESC',
    );
  }

  /// Deletes a user by [id]. Returns number of rows affected.
  Future<int> deleteUserById(int id) async {
    final db = await database;
    return await db.delete(
      usersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Returns a map of role → count for non-admin users.
  Future<Map<String, int>> getUserCountByRole() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT role, COUNT(*) as count
      FROM $usersTable
      WHERE role != 'admin'
      GROUP BY role
    ''');
    final Map<String, int> counts = {};
    for (final row in results) {
      counts[row['role'] as String] = (row['count'] as int?) ?? 0;
    }
    return counts;
  }

  // ─── Admin Queries — Emotion Logs ────────────────────────────────────────────

  /// Returns total number of emotion log entries (0 if table is empty).
  Future<int> getTotalEmotionLogs() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM $emotionLogsTable');
      return (result.first['count'] as int?) ?? 0;
    } catch (e) {
      developer.log('⚠️ getTotalEmotionLogs: $e', name: 'DatabaseHelper');
      return 0;
    }
  }

  /// Returns all emotion logs in reverse chronological order.
  Future<List<Map<String, dynamic>>> getAllEmotionLogs() async {
    try {
      final db = await database;
      return await db.query(
        emotionLogsTable,
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getAllEmotionLogs: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  /// Returns emotion logs for a specific [userId].
  Future<List<Map<String, dynamic>>> getEmotionLogsByUser(int userId) async {
    try {
      final db = await database;
      return await db.query(
        emotionLogsTable,
        where: 'child_id = ?',
        whereArgs: [userId],
        orderBy: 'timestamp DESC',
      );
    } catch (e) {
      developer.log('⚠️ getEmotionLogsByUser: $e', name: 'DatabaseHelper');
      return [];
    }
  }

  /// Inserts an emotion log row (used by detection pipeline).
  Future<int> insertEmotionLog(Map<String, dynamic> logData) async {
    final db = await database;
    return await db.insert(emotionLogsTable, logData);
  }

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  /// Closes the database connection. Call during app teardown if needed.
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
