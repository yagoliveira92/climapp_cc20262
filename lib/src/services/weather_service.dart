import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<List<WeatherForecastModel>> getWeatherForecast(
      List<String> listCitySearch,
      ) async {
    final enumEnv = EnviromentEnum.constants;

    final futures = listCitySearch.map((city) async {
      final encodedCity = Uri.encodeComponent(city);
      final uri =
          '${enumEnv.API_BASE_URL}?key=${enumEnv.API_KEY}&city_name=$encodedCity';

      try {
        final response = await http.get(Uri.parse(uri)).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            throw TimeoutException(
              'Tempo limite ao consultar o clima de $city.',
            );
          },
        );

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final jsonBody = jsonDecode(response.body);

          if (jsonBody['results'] != null) {
            final model = WeatherForecastModel.fromJson(jsonBody['results']);
            // Salva no banco local sempre que obtém sucesso na API
            await _databaseService.saveCityForecast(city, model);
            return model;
          }
        }
        throw HttpException(
          'Erro na API para $city. Status: ${response.statusCode}',
        );
      } catch (e) {
        debugPrint('Erro ao buscar $city na rede: $e. Tentando cache local...');

        try {
          // Tenta buscar do cache local se a requisição falhar
          final localModel = await _databaseService.getCityForecast(city);
          if (localModel != null) {
            return localModel;
          }
        } catch (dbError) {
          debugPrint('Erro ao buscar do banco local para $city: $dbError');
        }
        return null;
      }
    });

    final results = await Future.wait(futures);

    final List<WeatherForecastModel> listCity = results
        .whereType<WeatherForecastModel>()
        .toList();

    return listCity;
  }
}