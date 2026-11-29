import 'dart:async';
import 'dart:io';

import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_database_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:flutter/material.dart';

class ListCityController extends ChangeNotifier {
  ListCityController({
    required this.deviceInfoService,
    required this.weatherService,
    required this.weatherDatabaseService,
  });

  final WeatherService weatherService;
  final WeatherDatabaseService weatherDatabaseService;
  final DeviceInfoService deviceInfoService;

  String _deviceCountry = '';

  String get deviceCountry => _deviceCountry;

  List<WeatherForecastModel> allCities = [];

  List<WeatherForecastModel> filteredCities = [];

  bool isLoading = true;

  bool isShowingCachedData = false;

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
    isShowingCachedData = false;

    notifyListeners();

    try {
      // Obtém o país do dispositivo.
      // Uma falha nessa leitura não deve impedir o carregamento do clima.
      try {
        _deviceCountry = await deviceInfoService.getDeviceCountry();
      } catch (e) {
        debugPrint('Erro ao identificar o país do dispositivo: $e');
      }

      // Primeiro tenta buscar as informações atualizadas pela internet.
      final onlineCities = await weatherService.getWeatherForecast(
        listCitySearch,
      );

      // Exibe os dados recebidos da API.
      allCities = onlineCities;
      filteredCities = List.from(allCities);

      // Salva as previsões no SQLite.
      // Uma falha ao salvar não impede a exibição dos dados online.
      try {
        await weatherDatabaseService.saveWeatherForecasts(onlineCities);

        debugPrint('Previsões das cidades salvas no banco de dados.');
      } catch (databaseError) {
        debugPrint('Não foi possível salvar as previsões: $databaseError');
      }
    } catch (error) {
      // Se a consulta online falhar, tenta recuperar os dados locais.
      debugPrint('Erro ao consultar a API: $error');

      try {
        final cachedCities = await weatherDatabaseService.getWeatherForecasts();

        if (cachedCities.isNotEmpty) {
          allCities = cachedCities;
          filteredCities = List.from(allCities);

          isShowingCachedData = true;

          debugPrint(
            'Internet indisponível. Utilizando previsões salvas no SQLite.',
          );
        } else {
          errorMessage = _getErrorMessage(error);
        }
      } catch (databaseError) {
        errorMessage = _getErrorMessage(error);

        debugPrint('Erro ao recuperar previsões do banco: $databaseError');
      }
    } finally {
      isLoading = false;

      notifyListeners();
    }
  }

  String _getErrorMessage(Object error) {
    if (error is TimeoutException) {
      return error.message ??
          'A conexão demorou muito para responder. Tente novamente.';
    }

    if (error is HttpException) {
      return error.message;
    }

    return 'Não foi possível carregar as cidades.';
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
