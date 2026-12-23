import 'dart:async';
import 'package:sqflite_common/sqlite_api.dart';
import 'db_factory.dart';

/// Local SQLite database for the app.
///
/// Tables: users, orders, rewards, userRewards, drinks, session.
/// Tables have no reactive stream of their own, so [watch] re-loads data
/// each time [notify] is called for that table.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const _fileName = 'brew_and_co.db';
  static const _version = 1;

  Database? _db;
  final StreamController<String> _tableChanges =
      StreamController<String>.broadcast();

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;

    final factory = getDbFactory();
    final path = '${await factory.getDatabasesPath()}/$_fileName';
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onCreate: _onCreate,
      ),
    );
    _db = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        uid TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        photoUrl TEXT NOT NULL DEFAULT '',
        passwordHash TEXT NOT NULL,
        brewPoints INTEGER NOT NULL DEFAULT 0,
        tier TEXT NOT NULL DEFAULT 'Bronze',
        createdAt TEXT NOT NULL,
        favoriteIds TEXT NOT NULL DEFAULT '[]'
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        orderId TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        items TEXT NOT NULL,
        totalAmount REAL NOT NULL DEFAULT 0,
        pointsEarned INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        deliveryType TEXT NOT NULL DEFAULT 'pickup',
        paymentMethod TEXT NOT NULL DEFAULT 'cash',
        barista TEXT NOT NULL DEFAULT 'Alex',
        estimatedMinutes INTEGER NOT NULL DEFAULT 10,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE rewards (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        pointsCost INTEGER NOT NULL,
        type TEXT NOT NULL,
        isAvailable INTEGER NOT NULL DEFAULT 1,
        imageUrl TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE userRewards (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        rewardId TEXT NOT NULL,
        redeemedAt TEXT NOT NULL,
        isUsed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE drinks (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        uid TEXT
      )
    ''');

    await _seedRewards(db);
  }

  Future<void> _seedRewards(Database db) async {
    const rewards = [
      {
        'id': 'free-drink',
        'title': 'Free Signature Drink',
        'description': 'Any handcrafted drink, on the house.',
        'pointsCost': 300,
        'type': 'free_drink',
      },
      {
        'id': 'free-pastry',
        'title': 'Free Pastry',
        'description': 'A fresh pastry of your choice.',
        'pointsCost': 150,
        'type': 'free_pastry',
      },
      {
        'id': 'size-upgrade',
        'title': 'Size Upgrade',
        'description': 'Upgrade any drink to a large size.',
        'pointsCost': 80,
        'type': 'voucher',
      },
      {
        'id': 'birthday-treat',
        'title': 'Birthday Treat',
        'description': 'A special dessert for your birthday.',
        'pointsCost': 200,
        'type': 'birthday',
      },
    ];

    for (final reward in rewards) {
      await db.insert('rewards', {
        ...reward,
        'isAvailable': 1,
        'imageUrl': '',
      });
    }
  }

  /// Tell all listeners that the data in [table] changed.
  void notify(String table) {
    if (!_tableChanges.isClosed) _tableChanges.add(table);
  }

  /// Emit [load] now and again each time [table] changes.
  Stream<T> watch<T>(String table, Future<T> Function() load) async* {
    yield await load();
    yield* _tableChanges.stream
        .where((changed) => changed == table)
        .asyncMap((_) => load());
  }
}
