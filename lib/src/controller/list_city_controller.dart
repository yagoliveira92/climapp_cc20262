import 'dart:async';
import 'dart:io';

import 'package:climapp_cc20262/src/database/city_local_repository.dart';
import 'package:climapp_cc20262/src/models/city_local_entity.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:flutter/material.dart';

class ListCityController extends ChangeNotifier {
  ListCityController({
    required this.deviceInfoService,
    required this.weatherService,
    required this.localRepository,
  });

  final WeatherService weatherService;
  final DeviceInfoService deviceInfoService;
  final CityLocalRepository localRepository;

  bool isOfflineMode = false;
  String _deviceCountry = '';
  String get deviceCountry => _deviceCountry;
  List<WeatherForecastModel> allCities = [];
  List<WeatherForecastModel> filteredCities = [];
  bool isLoading = true;
  String errorMessage = '';

  final listCitySearch = [
    'Aracaju,SE',
    'Itabaiana,SE',
    'Salvador,BA',
    'Curitiba,PR',
  ];

  Future<void> loadCities() async {
    isLoading = true;
    errorMessage = '';
    isOfflineMode = false;
    notifyListeners();

    try {
      _deviceCountry = await deviceInfoService.getDeviceCountry();
      allCities = await weatherService.getWeatherForecast(listCitySearch);
      filteredCities = List.from(allCities);

      final entities = allCities
          .map(
            (item) => CityLocalEntity(
              name: item.cityName,
              state: item.city.contains(',')
                  ? item.city.split(',').last.trim()
                  : '',
              temp: item.temp.toDouble(),
              description: item.description,
              updatedAt: DateTime.now().toIso8601String(),
            ),
          )
          .toList();

      await localRepository.saveAllCities(entities);

      for (final city in allCities) {
        await localRepository.saveForecastsForCity(
          city.cityName,
          city.forecast,
        );
      }
    } on TimeoutException catch (e) {
      errorMessage =
          e.message ?? 'Deu ruim nas internet, vá botar crédito seu pobre';
      await _tryLoadFromCache();
    } on HttpException catch (e) {
      debugPrint('====================================');
      errorMessage = e.message;
      debugPrint(errorMessage);
      debugPrint('====================================');
      await _tryLoadFromCache();
    } on SocketException {
      errorMessage =
          'Parece que você está sem conexão com a internet. Verifique sua rede Wi-Fi ou dados móveis.';
      await _tryLoadFromCache();
    } catch (e) {
      debugPrint('Erro não tratado: $e');
      errorMessage = 'Ocorreu um erro inesperado ao carregar as cidades.';
      await _tryLoadFromCache();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _tryLoadFromCache() async {
    try {
      final cachedData = await localRepository.getAllCities();
      final mainCities = cachedData.where((c) => c.state != 'GPS').toList();

      if (mainCities.isNotEmpty) {
        final List<WeatherForecastModel> loadedModels = [];

        for (final cached in mainCities) {
          final forecasts =
              await localRepository.getForecastsForCity(cached.name);

          loadedModels.add(
            WeatherForecastModel(
              cityName: cached.name,
              city: '${cached.name}, ${cached.state}',
              temp: cached.temp?.toInt() ?? 0,
              description: cached.description ?? 'Sem dados',
              date: forecasts.isNotEmpty ? forecasts.first.date : '',
              time: '',
              conditionCode: '',
              currently: '',
              imgId: '',
              humidity: forecasts.isNotEmpty ? forecasts.first.humidity : 0,
              cloudiness:
                  forecasts.isNotEmpty ? forecasts.first.cloudiness : 0.0,
              rain: forecasts.isNotEmpty ? forecasts.first.rain : 0.0,
              windSpeedy:
                  forecasts.isNotEmpty ? forecasts.first.windSpeedy : '',
              windDirection: 0,
              windCardinal: '',
              sunrise: forecasts.isNotEmpty ? forecasts.first.sunrise : '',
              sunset: forecasts.isNotEmpty ? forecasts.first.sunset : '',
              moonPhase: forecasts.isNotEmpty ? forecasts.first.moonPhase : '',
              conditionSlug:
                  forecasts.isNotEmpty ? forecasts.first.condition : '',
              timezone: '',
              forecast: forecasts,
            ),
          );
        }

        allCities = loadedModels;
        filteredCities = List.from(allCities);
        isOfflineMode = true;
        errorMessage = '';
      }
    } catch (e) {
      debugPrint('Erro ao carregar cache SQLite: $e');
    }
  }

  void filterCities(String query) {
    if (query.isEmpty) {
      filteredCities = List.from(allCities);
    } else {
      filteredCities = allCities
          .where(
            (city) => city.cityName.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }
}