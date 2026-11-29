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
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cached_cities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        state TEXT NOT NULL,
        temp REAL,
        description TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_cached_cities_name ON cached_cities(name)
    ''');

    await _upgradeDB(db, 1, version);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE cached_cities ADD COLUMN condition_slug TEXT',
      );
      await db.execute('''
        CREATE TABLE city_forecasts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          city_name TEXT NOT NULL,
          date TEXT NOT NULL,
          weekday TEXT,
          max INTEGER,
          min INTEGER,
          humidity INTEGER,
          cloudiness REAL,
          rain REAL,
          rain_probability INTEGER,
          wind_speedy TEXT,
          sunrise TEXT,
          sunset TEXT,
          moon_phase TEXT,
          description TEXT,
          condition TEXT,
          UNIQUE(city_name, date)
        )
      ''');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
