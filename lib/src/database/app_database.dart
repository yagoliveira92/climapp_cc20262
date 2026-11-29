import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('climapp.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 3,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Habilita suporte a chaves estrangeiras no SQLite
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cached_cities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        state TEXT NOT NULL,
        temp REAL,
        description TEXT,
        condition_slug TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_cached_cities_name ON cached_cities(name)
    ''');

    await db.execute('''
      CREATE TABLE cached_forecasts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        city_name TEXT NOT NULL,
        date TEXT NOT NULL,
        weekday TEXT NOT NULL,
        max INTEGER NOT NULL,
        min INTEGER NOT NULL,
        humidity INTEGER NOT NULL,
        cloudiness REAL NOT NULL,
        rain REAL NOT NULL,
        rain_probability INTEGER NOT NULL,
        wind_speedy TEXT NOT NULL,
        sunrise TEXT NOT NULL,
        sunset TEXT NOT NULL,
        moon_phase TEXT NOT NULL,
        description TEXT NOT NULL,
        condition TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE(city_name, date),
        FOREIGN KEY (city_name) REFERENCES cached_cities(name) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_cached_forecasts_city ON cached_forecasts(city_name)
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE cached_forecasts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          city_name TEXT NOT NULL,
          date TEXT NOT NULL,
          weekday TEXT NOT NULL,
          max INTEGER NOT NULL,
          min INTEGER NOT NULL,
          humidity INTEGER NOT NULL,
          cloudiness REAL NOT NULL,
          rain REAL NOT NULL,
          rain_probability INTEGER NOT NULL,
          wind_speedy TEXT NOT NULL,
          sunrise TEXT NOT NULL,
          sunset TEXT NOT NULL,
          moon_phase TEXT NOT NULL,
          description TEXT NOT NULL,
          condition TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          UNIQUE(city_name, date),
          FOREIGN KEY (city_name) REFERENCES cached_cities(name) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE INDEX idx_cached_forecasts_city ON cached_forecasts(city_name)
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        ALTER TABLE cached_cities ADD COLUMN condition_slug TEXT
      ''');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
