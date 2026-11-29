import 'dart:async';
import 'dart:io';

import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:climapp_cc20262/src/database/city_local_repository.dart';

class ListCityController extends ChangeNotifier {
  ListCityController({
    required this.deviceInfoService,
    required this.weatherService,
  }) {
    _initConnectivityListener();
    loadCities();
  }

  final WeatherService weatherService;
  final DeviceInfoService deviceInfoService;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  final CityLocalRepository localRepository;
  // Flag opcional para a UI saber se está exibindo dados em cache/offline
  bool isOfflineMode = false;
  String _deviceCountry = '';
  String get deviceCountry => _deviceCountry;
  List<WeatherForecastModel> allCities = [];
  List<WeatherForecastModel> filteredCities = [];
  bool isLoading = true;
  String errorMessage = '';

  final listCitySearch = [
    'Aracaju',
    'Itabaiana',
    'Sao Paulo',
    'Rio de Janeiro',
    'Salvador',
    'Belo Horizonte',
    'Brasilia',
    'Curitiba',
    'Fortaleza',
    'Manaus',
    'Recife',
    'Porto Alegre'
  ];

  Future<void> loadCities() async {
    isLoading = true;
    errorMessage = '';
    isOfflineMode = false;
    notifyListeners();

    const noCacheMessage = 'Lil bro não tem internet, coloque crédito seu pobre';
    const hasCacheMessage =
        'Sem conexão com a Internet. Mostrando apenas as atualizações salvas anteriormente.';

    try {
      // 1. Fluxo Online: Requisição à API remota
      allCities = await weatherService.getWeatherForecast(listCitySearch);
      filteredCities = List.from(allCities);

      if (allCities.isEmpty) {
        errorMessage = noCacheMessage;
      }
    } on TimeoutException catch (_) {
      errorMessage = allCities.isEmpty ? noCacheMessage : hasCacheMessage;
    } on SocketException catch (_) {
      errorMessage = allCities.isEmpty ? noCacheMessage : hasCacheMessage;
    } on http.ClientException catch (_) {
      errorMessage = allCities.isEmpty ? noCacheMessage : hasCacheMessage;
    } on HttpException catch (e) {
      if (allCities.isEmpty) {
        errorMessage = e.message.isNotEmpty ? e.message : noCacheMessage;
      } else {
        errorMessage = hasCacheMessage;
      }
      debugPrint('====================================');
      debugPrint(errorMessage);
      debugPrint('====================================');
      await _tryLoadFromCache();
    } on SocketException catch (_) {
      // Falha comum sem conexão de rede/Wi-Fi desativado
      errorMessage =
          'Sem conexão com a internet. Exibindo dados locais salvos.';
      await _tryLoadFromCache();
    } catch (e) {
      errorMessage = allCities.isEmpty ? noCacheMessage : hasCacheMessage;
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Tenta resgatar as previsões persistidas localmente caso a conexão falhe
  Future<void> _tryLoadFromCache() async {
    final cachedData = await localRepository.getAllCities();

    if (cachedData.isNotEmpty) {
      // Converte as entidades persistidas do banco para a lista consumida pela UI
      allCities = cachedData
          .map(
            (cached) => WeatherForecastModel(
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
            ),
          )
          .toList();

      filteredCities = List.from(allCities);
      isOfflineMode = true;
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

  void _initConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
        results,
        ) {
      final isOffline =
          results.contains(ConnectivityResult.none) || results.isEmpty;

      if (isOffline && !isLoading) {
        if (allCities.isEmpty) {
          errorMessage = 'Lil bro não tem internet, coloque crédito seu pobre';
        } else {
          errorMessage =
          'Sem conexão com a Internet. Mostrando apenas as atualizações salvas anteriormente.';
        }
        notifyListeners();
      } else if (!isOffline && errorMessage.isNotEmpty && !isLoading) {
        loadCities();
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}