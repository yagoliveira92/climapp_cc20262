import 'package:climapp_cc20262/src/models/city_local_entity.dart';
import 'package:climapp_cc20262/src/models/forecast_model.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

class CityLocalRepository {
  final AppDatabase _dbProvider;

  CityLocalRepository({AppDatabase? dbProvider})
    : _dbProvider = dbProvider ?? AppDatabase.instance;

  Future<void> saveCity(CityLocalEntity city) async {
    final db = await _dbProvider.database;
    await db.insert(
      'cached_cities',
      city.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveAllCities(List<CityLocalEntity> cities) async {
    final db = await _dbProvider.database;
    final batch = db.batch();
    for (final city in cities) {
      batch.insert(
        'cached_cities',
        city.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<CityLocalEntity>> getAllCities() async {
    final db = await _dbProvider.database;
    final result = await db.query('cached_cities', orderBy: 'name ASC');
    return result.map((map) => CityLocalEntity.fromMap(map)).toList();
  }

  Future<void> saveForecastsForCity(
    String cityName,
    List<ForecastModel> forecasts,
  ) async {
    final db = await _dbProvider.database;
    final batch = db.batch();

    batch.delete(
      'cached_forecasts',
      where: 'city_name = ?',
      whereArgs: [cityName],
    );

    for (final forecast in forecasts) {
      final map = forecast.toMap();
      map['city_name'] = cityName;
      batch.insert(
        'cached_forecasts',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<ForecastModel>> getForecastsForCity(String cityName) async {
    final db = await _dbProvider.database;
    final result = await db.query(
      'cached_forecasts',
      where: 'city_name = ?',
      whereArgs: [cityName],
      orderBy: 'id ASC',
    );
    return result.map((map) => ForecastModel.fromMap(map)).toList();
  }

  Future<int> clearCache() async {
    final db = await _dbProvider.database;
    await db.delete('cached_forecasts');
    return await db.delete('cached_cities');
  }
}