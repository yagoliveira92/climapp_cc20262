import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/models/forecast_model.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/weather_forecast_cache.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('shows a temporary service error when the API returns 503', () async {
    final weatherService = WeatherService(
      clientFactory: () =>
          MockClient((request) async => http.Response('', 503)),
    );
    final controller = ListCityController(
      deviceInfoService: _FakeDeviceInfoService(),
      weatherService: weatherService,
      weatherForecastCache: _FakeWeatherForecastCache(),
    );
    addTearDown(controller.dispose);

    await controller.loadCities();

    expect(controller.errorTitle, 'Serviço temporariamente indisponível');
    expect(controller.errorMessage, contains('HTTP 503'));
    expect(controller.isLoading, isFalse);
  });

  test('shows cached cities when the API is unavailable', () async {
    final controller = ListCityController(
      deviceInfoService: _FakeDeviceInfoService(),
      weatherService: WeatherService(
        clientFactory: () =>
            MockClient((request) async => http.Response('', 503)),
      ),
      weatherForecastCache: _FakeWeatherForecastCache([_cachedCity()]),
    );
    addTearDown(controller.dispose);

    await controller.loadCities();

    expect(controller.isShowingCachedData, isTrue);
    expect(controller.filteredCities.single.cityName, 'Aracaju');
    expect(controller.filteredCities.single.forecast.single.max, 30);
  });
}

class _FakeDeviceInfoService extends DeviceInfoService {
  @override
  Future<String> getDeviceCountry() async => 'BR';
}

class _FakeWeatherForecastCache implements WeatherForecastCache {
  _FakeWeatherForecastCache([this.cities = const []]);

  final List<WeatherForecastModel> cities;

  @override
  Future<List<WeatherForecastModel>> getAll() async => cities;

  @override
  Future<void> saveAll(List<WeatherForecastModel> cities) async {}
}

WeatherForecastModel _cachedCity() {
  return WeatherForecastModel(
    temp: 27,
    date: '28/11/2026',
    time: '12:00',
    conditionCode: '27',
    description: 'Ensolarado',
    currently: 'dia',
    city: 'Aracaju,SE',
    imgId: '1',
    humidity: 70,
    cloudiness: 0,
    rain: 0,
    windSpeedy: '10 km/h',
    windDirection: 90,
    windCardinal: 'L',
    sunrise: '05:00',
    sunset: '17:00',
    moonPhase: 'full',
    conditionSlug: 'clear_day',
    cityName: 'Aracaju',
    timezone: '-03:00',
    forecast: [
      ForecastModel(
        date: '29/11/2026',
        weekday: 'Domingo',
        max: 30,
        min: 22,
        humidity: 70,
        cloudiness: 0,
        rain: 0,
        rainProbability: 0,
        windSpeedy: '10 km/h',
        sunrise: '05:00',
        sunset: '17:00',
        moonPhase: 'full',
        description: 'Ensolarado',
        condition: 'clear_day',
      ),
    ],
  );
}
