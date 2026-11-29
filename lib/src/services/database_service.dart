import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/models/forecast_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('weather_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE city_weather (
        cityName TEXT PRIMARY KEY,
        temp INTEGER,
        currently TEXT,
        description TEXT,
        forecastJson TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE forecasts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cityName TEXT NOT NULL,
        date TEXT NOT NULL,
        weekday TEXT NOT NULL,
        max INTEGER NOT NULL,
        min INTEGER NOT NULL,
        humidity INTEGER NOT NULL,
        cloudiness REAL NOT NULL,
        rain REAL NOT NULL,
        rainProbability INTEGER NOT NULL,
        windSpeedy TEXT NOT NULL,
        sunrise TEXT NOT NULL,
        sunset TEXT NOT NULL,
        moonPhase TEXT NOT NULL,
        description TEXT NOT NULL,
        condition TEXT NOT NULL
      )
    ''');
  }

  Future<void> saveCityForecast(
    String cityName,
    WeatherForecastModel model,
  ) async {
    final db = await database;

    await db.insert('city_weather', {
      'cityName': cityName,
      'temp': model.temp,
      'currently': model.currently,
      'description': model.description,
      'forecastJson': jsonEncode(model.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    await db.delete('forecasts', where: 'cityName = ?', whereArgs: [cityName]);

    for (var forecast in model.forecast) {
      await db.insert('forecasts', {
        'cityName': cityName,
        'date': forecast.date,
        'weekday': forecast.weekday,
        'max': forecast.max,
        'min': forecast.min,
        'humidity': forecast.humidity,
        'cloudiness': forecast.cloudiness,
        'rain': forecast.rain,
        'rainProbability': forecast.rainProbability,
        'windSpeedy': forecast.windSpeedy,
        'sunrise': forecast.sunrise,
        'sunset': forecast.sunset,
        'moonPhase': forecast.moonPhase,
        'description': forecast.description,
        'condition': forecast.condition,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<WeatherForecastModel?> getCityForecast(String cityName) async {
    final db = await database;
    final result = await db.query(
      'city_weather',
      where: 'cityName = ?',
      whereArgs: [cityName],
    );

    if (result.isNotEmpty) {
      final jsonString = result.first['forecastJson'] as String;
      return WeatherForecastModel.fromJson(jsonDecode(jsonString));
    }
    return null;
  }

  Future<List<ForecastModel>> getDaysForecast(String cityName) async {
    final db = await database;
    final result = await db.query(
      'forecasts',
      where: 'cityName = ?',
      whereArgs: [cityName],
    );

    return result
        .map(
          (json) => ForecastModel(
            date: json['date'] as String,
            weekday: json['weekday'] as String,
            max: json['max'] as int,
            min: json['min'] as int,
            humidity: json['humidity'] as int,
            cloudiness: (json['cloudiness'] as num).toDouble(),
            rain: (json['rain'] as num).toDouble(),
            rainProbability: json['rainProbability'] as int,
            windSpeedy: json['windSpeedy'] as String,
            sunrise: json['sunrise'] as String,
            sunset: json['sunset'] as String,
            moonPhase: json['moonPhase'] as String,
            description: json['description'] as String,
            condition: json['condition'] as String,
          ),
        )
        .toList();
  }
}
