import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/screens/list_city_screen.dart';
import 'package:climapp_cc20262/src/screens/weather_city_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationCityScreen extends StatelessWidget {
  const NotificationCityScreen({required this.cityName, super.key});

  final String cityName;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ListCityController>();

    if (controller.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final wanted = cityName.split(',').first.trim().toLowerCase();
    final city = controller.allCities
        .where((item) => item.cityName.toLowerCase() == wanted)
        .firstOrNull;

    if (city == null) return const ListCityScreen();
    return WeatherCityScreen(weatherForecastModel: city);
  }
}
