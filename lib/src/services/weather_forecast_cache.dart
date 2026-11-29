import 'dart:convert';
import 'dart:io' show Platform;

import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class WeatherForecastCache {
  Future<void> saveAll(List<WeatherForecastModel> cities);

  Future<List<WeatherForecastModel>> getAll();
}

class SqliteWeatherForecastCache implements WeatherForecastCache {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final path =
        '${await getDatabasesPath()}${Platform.pathSeparator}weather.db';
    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE city_weather (
            city_name TEXT PRIMARY KEY,
            payload TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE daily_forecasts (
            city_name TEXT NOT NULL,
            forecast_date TEXT NOT NULL,
            weekday TEXT NOT NULL,
            maximum INTEGER NOT NULL,
            minimum INTEGER NOT NULL,
            humidity INTEGER NOT NULL,
            cloudiness REAL NOT NULL,
            rain REAL NOT NULL,
            rain_probability INTEGER NOT NULL,
            wind_speedy TEXT NOT NULL,
            sunrise TEXT NOT NULL,
            sunset TEXT NOT NULL,
            moon_phase TEXT NOT NULL,
            description TEXT NOT NULL,
            weather_condition TEXT NOT NULL,
            PRIMARY KEY (city_name, forecast_date),
            FOREIGN KEY (city_name) REFERENCES city_weather(city_name)
              ON DELETE CASCADE
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<void> saveAll(List<WeatherForecastModel> cities) async {
    final db = await database;
    await db.transaction((transaction) async {
      for (final city in cities) {
        await transaction.delete(
          'city_weather',
          where: 'city_name = ?',
          whereArgs: [city.cityName],
        );
        await transaction.insert('city_weather', {
          'city_name': city.cityName,
          'payload': jsonEncode(city.toMap()),
        });
        for (final forecast in city.forecast) {
          await transaction.insert('daily_forecasts', {
            'city_name': city.cityName,
            'forecast_date': forecast.date,
            'weekday': forecast.weekday,
            'maximum': forecast.max,
            'minimum': forecast.min,
            'humidity': forecast.humidity,
            'cloudiness': forecast.cloudiness,
            'rain': forecast.rain,
            'rain_probability': forecast.rainProbability,
            'wind_speedy': forecast.windSpeedy,
            'sunrise': forecast.sunrise,
            'sunset': forecast.sunset,
            'moon_phase': forecast.moonPhase,
            'description': forecast.description,
            'weather_condition': forecast.condition,
          });
        }
      }
    });
  }

  @override
  Future<List<WeatherForecastModel>> getAll() async {
    final db = await database;
    final cities = await db.query('city_weather', orderBy: 'city_name');
    final result = <WeatherForecastModel>[];

    for (final city in cities) {
      final forecastRows = await db.query(
        'daily_forecasts',
        where: 'city_name = ?',
        whereArgs: [city['city_name']],
        orderBy: 'forecast_date',
      );
      final payload = jsonDecode(city['payload']! as String) as Map;
      payload['forecast'] = forecastRows.map(_forecastJson).toList();
      result.add(
        WeatherForecastModel.fromJson(Map<String, dynamic>.from(payload)),
      );
    }

    return result;
  }

  Map<String, dynamic> _forecastJson(Map<String, Object?> row) {
    return {
      'date': row['forecast_date'],
      'weekday': row['weekday'],
      'max': row['maximum'],
      'min': row['minimum'],
      'humidity': row['humidity'],
      'cloudiness': row['cloudiness'],
      'rain': row['rain'],
      'rain_probability': row['rain_probability'],
      'wind_speedy': row['wind_speedy'],
      'sunrise': row['sunrise'],
      'sunset': row['sunset'],
      'moon_phase': row['moon_phase'],
      'description': row['description'],
      'condition': row['weather_condition'],
    };
  }
}
