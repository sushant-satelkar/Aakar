import 'dart:convert';
import 'dart:developer' as developer;
import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import 'email_service.dart';

/// 🔐 Authentication Service — SQLite-backed user management
class AuthService {
  static Database? _db;
  static const String _sessionBoxName = 'aakar_session';
  static const String _sessionKey = 'logged_in_user_id';

  // ─── Database Initialization ───────────────────────────────────────────────

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'aakar_users.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createUsersTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Drop and recreate table to support all 4 roles with new CHECK constraint
        await db.execute('DROP TABLE IF EXISTS users');
        await _createUsersTable(db);
      },
    );
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('child','parent','teacher','therapist')),
        created_at TEXT NOT NULL,
        is_verified INTEGER DEFAULT 0
      )
    ''');
  }

  // ─── Password Hashing ──────────────────────────────────────────────────────

  String _hashPassword(String password) {
    try {
      final salt = BCrypt.gensalt();
      final hashed = BCrypt.hashpw(password, salt);
      if (hashed.isEmpty) {
        throw Exception("Password processing failed: Hash is empty");
      }
      return hashed;
    } catch (e) {
      developer.log('HASHING ERROR: $e', name: 'AuthService');
      rethrow;
    }
  }

  // ─── Password Validation ───────────────────────────────────────────────────

  /// Returns null if valid, or an error message string if invalid.
  String? _validatePassword(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least 1 uppercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least 1 number';
    }
    return null;
  }

  // ─── Session Management ────────────────────────────────────────────────────

  Future<void> _saveSession(int userId) async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.put(_sessionKey, userId);
  }

  Future<int?> _getSessionUserId() async {
    final box = await Hive.openBox(_sessionBoxName);
    return box.get(_sessionKey) as int?;
  }

  Future<void> clearSession() async {
    final box = await Hive.openBox(_sessionBoxName);
    await box.delete(_sessionKey);
  }

  // ─── User Registration ─────────────────────────────────────────────────────

  /// Registers a new user. Throws Exception on specific failures.
  Future<void> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    // 1. Initial Validation
    String normalizedRole = role.toLowerCase().trim();
    final allowedRoles = ['child', 'parent', 'teacher', 'therapist'];

    if (fullName.trim().isEmpty) throw Exception('Full name is required');
    if (!_isValidEmail(email)) throw Exception('Enter a valid email address');
    
    final passwordError = _validatePassword(password);
    if (passwordError != null) throw Exception(passwordError);

    if (!allowedRoles.contains(normalizedRole)) {
      throw Exception('Invalid role selected');
    }

    try {
      final db = await database;
      
      // 2. Hash Password (BCrypt)
      final hashedPassword = _hashPassword(password);

      // 3. Database Insertion
      final id = await db.insert('users', {
        'full_name': fullName.trim(),
        'email': email.toLowerCase().trim(),
        'password_hash': hashedPassword,
        'role': normalizedRole,
        'created_at': DateTime.now().toIso8601String(),
        'is_verified': 0,
      }, conflictAlgorithm: ConflictAlgorithm.fail);

      // 4. Start Session
      await _saveSession(id);

      // 5. Welcome Email (Non-blocking & Safe)
      _dispatchWelcomeEmail(email, fullName, normalizedRole);

    } catch (e) {
      developer.log('REGISTRATION ERROR: $e', name: 'AuthService');
      print('REGISTRATION ERROR: $e'); // Print to console as requested

      if (e.toString().contains('UNIQUE constraint failed')) {
        throw Exception('Email already registered');
      } else {
        throw Exception('Registration failed due to system error');
      }
    }
  }

  /// Dispatches email without blocking the registration flow
  void _dispatchWelcomeEmail(String email, String fullName, String role) {
    try {
      EmailService.sendWelcomeEmail(
        email: email.toLowerCase().trim(),
        fullName: fullName.trim(),
        role: role,
      ).catchError((e) {
        developer.log('EMAIL FAILED BUT USER CREATED: $e', name: 'AuthService');
        print('EMAIL FAILED BUT USER CREATED: $e');
      });
    } catch (e) {
      developer.log('EMAIL DISPATCH ERROR: $e', name: 'AuthService');
      print('EMAIL DISPATCH ERROR: $e');
    }
  }

  /// Returns the user on success, or null if credentials are wrong.
  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email.toLowerCase().trim()],
      );

      if (results.isEmpty) return null;

      final userData = results.first;
      final storedHash = userData['password_hash'] as String;

      // BCrypt verification
      if (BCrypt.checkpw(password, storedHash)) {
        final user = UserModel.fromMap(userData);
        await _saveSession(user.id!);
        return user;
      }
      
      return null;
    } catch (e) {
      developer.log('LOGIN ERROR: $e', name: 'AuthService');
      return null;
    }
  }

  // ─── Session User ──────────────────────────────────────────────────────────

  Future<UserModel?> getCurrentUser() async {
    final userId = await _getSessionUserId();
    if (userId == null) return null;

    try {
      final db = await database;
      final results = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      if (results.isEmpty) return null;
      return UserModel.fromMap(results.first);
    } catch (_) {
      return null;
    }
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }
}
