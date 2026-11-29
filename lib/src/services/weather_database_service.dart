import 'dart:convert';

import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class WeatherDatabaseService {
  static const String _databaseName = 'climapp_weather.db';
  static const String _tableName = 'weather_cache';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            city_name TEXT PRIMARY KEY,
            data_json TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            city_order INTEGER NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  // Salva ou atualiza as previsões das cidades.
  Future<void> saveWeatherForecasts(List<WeatherForecastModel> cities) async {
    final db = await database;

    final batch = db.batch();

    for (int i = 0; i < cities.length; i++) {
      final city = cities[i];

      batch.insert(_tableName, {
        'city_name': city.cityName,
        'data_json': jsonEncode(city.toMap()),
        'updated_at': DateTime.now().toIso8601String(),
        'city_order': i,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  // Recupera as previsões armazenadas no dispositivo.
  Future<List<WeatherForecastModel>> getWeatherForecasts() async {
    final db = await database;

    final List<Map<String, Object?>> records = await db.query(
      _tableName,
      orderBy: 'city_order ASC',
    );

    return records.map((record) {
      final decodedData = jsonDecode(record['data_json'] as String);

      return WeatherForecastModel.fromJson(
        Map<String, dynamic>.from(decodedData as Map),
      );
    }).toList();
  }
}
