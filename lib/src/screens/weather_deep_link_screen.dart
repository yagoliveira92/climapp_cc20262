import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/screens/weather_city_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WeatherDeepLinkScreen extends StatelessWidget {
  const WeatherDeepLinkScreen({required this.cityQuery, super.key});

  final String cityQuery;

  @override
  Widget build(BuildContext context) {
    return Consumer<ListCityController>(
      builder: (context, controller, child) {
        if (controller.isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF05051F),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF7693FF)),
            ),
          );
        }

        final String query = cityQuery.split(',').first.trim().toLowerCase();
        final List<WeatherForecastModel> matches = query.isEmpty
            ? <WeatherForecastModel>[]
            : controller.allCities
                  .where((city) => city.cityName.toLowerCase().contains(query))
                  .toList();

        if (matches.isNotEmpty) {
          return WeatherCityScreen(weatherForecastModel: matches.first);
        }

        return Scaffold(
          backgroundColor: const Color(0xFF05051F),
          appBar: AppBar(
            backgroundColor: const Color(0xFF00457D),
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Não encontramos "$cityQuery" na sua lista de cidades.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        );
      },
    );
  }
}
