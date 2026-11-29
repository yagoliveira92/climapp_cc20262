import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:climapp_cc20262/src/database/city_local_repository.dart';
import 'package:climapp_cc20262/src/models/city_local_entity.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:climapp_cc20262/src/utils/country_helper.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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

  DateTime? lastSync;

  String _deviceCountry = '';
  String get deviceCountry => _deviceCountry;

  String get deviceCountryLabel => CountryHelper.format(_deviceCountry);

  List<WeatherForecastModel> allCities = [];
  List<WeatherForecastModel> filteredCities = [];
  bool isLoading = true;
  String errorMessage = '';
  String _searchQuery = '';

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

    _deviceCountry = await deviceInfoService.getDeviceCountry();

    try {
      allCities = await weatherService.getWeatherForecast(listCitySearch);
      lastSync = DateTime.now();
      await _saveToCache();
    } on TimeoutException catch (e) {
      debugPrint('Timeout na API: ${e.message}');
      errorMessage = 'A conexão demorou demais para responder. Verifique sua internet e tente novamente.';
      await _tryLoadFromCache();
    } on HttpException catch (e) {
      debugPrint('Erro HTTP na API: ${e.message}');
      errorMessage = 'O serviço de clima não respondeu como esperado. Tente novamente em instantes.';
      await _tryLoadFromCache();
    } on SocketException catch (_) {
      errorMessage = 'Sem conexão com a internet.';
      await _tryLoadFromCache();
    } on http.ClientException catch (e) {
      debugPrint('Falha de rede no cliente HTTP: ${e.message}');
      errorMessage = 'Sem conexão com a internet.';
      await _tryLoadFromCache();
    } catch (e) {
      debugPrint('Erro inesperado: $e');
      errorMessage = 'Não foi possível carregar a previsão agora.';
      await _tryLoadFromCache();
    } finally {
      if (allCities.isEmpty && errorMessage.isNotEmpty) {
        errorMessage =
            '$errorMessage Ainda não há dados salvos neste aparelho.';
      }
      _applyFilter();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveToCache() async {
    try {
      final String now = DateTime.now().toIso8601String();
      final entities = allCities
          .map(
            (item) => CityLocalEntity(
              name: item.cityName,
              state: item.city.contains(',')
                  ? item.city.split(',').last.trim()
                  : '',
              temp: item.temp.toDouble(),
              description: item.description,
              updatedAt: now,
              // JSON completo: permite abrir a tela de detalhes offline
              payload: jsonEncode(item.toMap()),
            ),
          )
          .toList();

      await localRepository.saveAllCities(entities);
    } catch (e) {
      debugPrint('Falha ao salvar o cache local: $e');
    }
  }

  /// Tenta resgatar as previsões persistidas localmente caso a conexão falhe
  Future<void> _tryLoadFromCache() async {
    try {
      final cachedData = await localRepository.getAllCities();
      if (cachedData.isEmpty) return;

      allCities = cachedData.map(_entityToModel).toList();
      lastSync = _latestUpdate(cachedData);
      isOfflineMode = true;
    } catch (e) {
      debugPrint('Falha ao ler o cache local: $e');
    }
  }

  /// Converte a entidade do banco no modelo consumido pela UI.
  WeatherForecastModel _entityToModel(CityLocalEntity cached) {
    final payload = cached.payload;
    if (payload != null && payload.isNotEmpty) {
      try {
        return WeatherForecastModel.fromJson(
          jsonDecode(payload) as Map<String, dynamic>,
        );
      } catch (e) {
        debugPrint('Payload local inválido para ${cached.name}: $e');
      }
    }

    // Registro antigo (sem payload): só temos os dados básicos da lista
    return WeatherForecastModel(
      cityName: cached.name,
      city: '${cached.name}, ${cached.state}',
      temp: cached.temp?.toInt() ?? 0,
      description: cached.description ?? 'Sem dados',
      date: '',
      time: '',
      conditionCode: '',
      currently: '',
      imgId: '',
      humidity: 0,
      cloudiness: 0.0,
      rain: 0.0,
      windSpeedy: '',
      windDirection: 0,
      windCardinal: '',
      sunrise: '',
      sunset: '',
      moonPhase: '',
      conditionSlug: '',
      timezone: '',
      forecast: [],
    );
  }

  DateTime? _latestUpdate(List<CityLocalEntity> entities) {
    DateTime? latest;
    for (final entity in entities) {
      final date = DateTime.tryParse(entity.updatedAt);
      if (date != null && (latest == null || date.isAfter(latest))) {
        latest = date;
      }
    }
    return latest;
  }

  void filterCities(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      filteredCities = List<WeatherForecastModel>.from(allCities);
    } else {
      filteredCities = allCities
          .where((city) => city.cityName.toLowerCase().contains(query))
          .toList();
    }
  }
}
