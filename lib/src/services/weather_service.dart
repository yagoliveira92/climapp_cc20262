import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  Future<List<WeatherForecastModel>> getWeatherForecast(
    List<String> listCitySearch,
  ) async {
    final enumEnv = EnviromentEnum.constants;
    final List<WeatherForecastModel> listCity = [];

    for (var city in listCitySearch) {
      final uri = Uri.parse(
        enumEnv.API_BASE_URL,
      ).replace(queryParameters: {'key': enumEnv.API_KEY, 'city_name': city});

      final results = await _fetchResults(uri);
      listCity.add(WeatherForecastModel.fromJson(results));
    }
    return listCity;
  }

  /// Clima da região onde o usuário está, consultando a API pelas
  /// coordenadas (parâmetros lat e lon do HG Weather).
  Future<WeatherForecastModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final enumEnv = EnviromentEnum.constants;
    final uri = Uri.parse(enumEnv.API_BASE_URL).replace(
      queryParameters: {
        'key': enumEnv.API_KEY,
        'lat': latitude.toString(),
        'lon': longitude.toString(),
      },
    );

    final results = await _fetchResults(uri);
    return WeatherForecastModel.fromJson(results);
  }

  /// Faz a requisição GET com timeout de 5s e devolve o campo `results`.
  /// Lança TimeoutException ou HttpException em caso de falha.
  Future<Map<String, dynamic>> _fetchResults(Uri uri) async {
    final response = await http
        .get(uri)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            throw TimeoutException(
              'A requisição excedeu o tempo limite de 5 segundos.',
            );
          },
        );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body)['results'] as Map<String, dynamic>;
    }

    throw HttpException(
      'O serviço de clima respondeu com erro (código ${response.statusCode}).',
      uri: uri,
    );
  }
}
