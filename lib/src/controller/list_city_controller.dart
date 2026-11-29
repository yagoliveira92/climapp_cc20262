import 'dart:async';
import 'dart:io';

import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
    notifyListeners();

    const noCacheMessage = 'Lil bro não tem internet, coloque crédito seu pobre';
    const hasCacheMessage =
        'Sem conexão com a Internet. Mostrando apenas as atualizações salvas anteriormente.';

    try {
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
    } catch (e) {
      errorMessage = allCities.isEmpty ? noCacheMessage : hasCacheMessage;
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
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