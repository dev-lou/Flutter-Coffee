import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite_common/sqlite_api.dart' show ConflictAlgorithm;
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../models/user_model.dart';

/// Local email/password auth backed by the SQLite `users` and `session` tables.
class AuthRepository {
  final AppDatabase _db = AppDatabase.instance;
  final StreamController<UserModel?> _authController =
      StreamController<UserModel?>.broadcast();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Stream<UserModel?> get authStateChanges async* {
    yield await restoreSession();
    yield* _authController.stream;
  }

  Future<UserModel?> restoreSession() async {
    final db = await _db.database;
    final rows = await db.query('session', where: 'id = 1', limit: 1);
    final uid = rows.isEmpty ? null : rows.first['uid'] as String?;
    _currentUser = uid == null ? null : await _loadUser(uid);
    return _currentUser;
  }

  Future<UserModel?> signInWithEmail(String email, String password) async {
    final db = await _db.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) throw Exception('Invalid login credentials');

    final row = rows.first;
    if (row['passwordHash'] != _hash(password)) {
      throw Exception('Invalid login credentials');
    }
    return _startSession(row);
  }

  Future<UserModel?> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw Exception('Email address is invalid');
    }
    if (password.length < 6) {
      throw Exception('Password should be at least 6 characters');
    }

    final db = await _db.database;
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (existing.isNotEmpty) throw Exception('User already registered');

    final user = UserModel(
      uid: const Uuid().v4(),
      name: name.trim().isEmpty ? 'Coffee Lover' : name.trim(),
      email: normalized,
      brewPoints: 0,
      tier: 'Bronze',
      createdAt: DateTime.now(),
    );

    await db.insert('users', {
      'uid': user.uid,
      'name': user.name,
      'email': user.email,
      'photoUrl': user.photoUrl,
      'passwordHash': _hash(password),
      'brewPoints': user.brewPoints,
      'tier': user.tier,
      'createdAt': user.createdAt.toIso8601String(),
      'favoriteIds': jsonEncode(user.favoriteIds),
    });
    _db.notify('users');

    final row = await _loadRow(user.uid);
    return row == null ? null : _startSession(row);
  }

  Future<void> signOut() async {
    final db = await _db.database;
    await db.delete('session');
    _currentUser = null;
    if (!_authController.isClosed) _authController.add(null);
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.watch('users', () => _loadUser(uid));
  }

  Future<UserModel?> _startSession(Map<String, Object?> row) async {
    final uid = row['uid'] as String;
    final db = await _db.database;
    await db.insert(
      'session',
      {'id': 1, 'uid': uid},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final user = _userFromRow(row);
    _currentUser = user;
    if (!_authController.isClosed) _authController.add(user);
    return user;
  }

  Future<Map<String, Object?>?> _loadRow(String uid) async {
    final db = await _db.database;
    final rows = await db.query(
      'users',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<UserModel?> _loadUser(String uid) async {
    final row = await _loadRow(uid);
    return row == null ? null : _userFromRow(row);
  }

  UserModel _userFromRow(Map<String, Object?> row) {
    return UserModel.fromMap(Map<String, dynamic>.from(row));
  }

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();
}
