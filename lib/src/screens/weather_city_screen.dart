import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/widgets/offline_banner_widget.dart';
import 'package:climapp_cc20262/src/widgets/weather_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WeatherCityScreen extends StatefulWidget {
  const WeatherCityScreen({required this.weatherForecastModel, super.key});

  final WeatherForecastModel weatherForecastModel;

  @override
  _WeatherCityScreenState createState() => _WeatherCityScreenState();
}

class _WeatherCityScreenState extends State<WeatherCityScreen> {
  EnviromentEnum envEnum = EnviromentEnum.constants;
  final CarouselController _controller = CarouselController();

  @override
  Widget build(BuildContext context) {
    final forecast = widget.weatherForecastModel.forecast;
    final isOffline = context.select<ListCityController, bool>(
      (controller) => controller.isOfflineMode,
    );
    final lastSync = context.select<ListCityController, DateTime?>(
      (controller) => controller.lastSync,
    );

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF05051F),
      appBar: AppBar(
        backgroundColor: Color(0xFF00457D),
        centerTitle: true,
        title: Text(
          widget.weatherForecastModel.cityName,
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFF00457D), Color(0xFF05051F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: .all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                if (isOffline) OfflineBannerWidget(lastSync: lastSync),
                Container(
                  padding: .all(16),
                  decoration: BoxDecoration(
                    color: Color(0xFF4463D5),
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Hoje: ${widget.weatherForecastModel.date}',
                        style: TextStyle(fontSize: 20, fontWeight: .w600),
                      ),
                      // SVG da API; offline cai para um ícone do Material
                      WeatherIconWidget(
                        slug: widget.weatherForecastModel.conditionSlug,
                        fallbackSize: 120,
                      ),
                      Text(
                        '${widget.weatherForecastModel.temp}°',
                        style: TextStyle(fontSize: 50, fontWeight: .bold),
                      ),
                      Text(
                        widget.weatherForecastModel.description,
                        style: TextStyle(fontSize: 20),
                      ),
                      SizedBox(height: 20),
                      if (forecast.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.thermostat,
                              color: Colors.redAccent,
                              size: 33,
                            ),
                            Text(
                              "Min/Max:",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 21,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                "${forecast[0].min}°/${forecast[0].max}°",
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 21),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                if (forecast.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'A previsão dos próximos dias não está disponível offline. '
                      'Conecte-se à internet para carregá-la.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 250),
                    child: CarouselView(
                      controller: _controller,
                      itemExtent: 200,
                      shrinkExtent: 200,
                      children: List<Widget>.generate(
                        forecast.length,
                        (int index) => Container(
                          padding: EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Color(0xFF05051F).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                forecast[index].weekday,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: .w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '(${forecast[index].date})',
                                style: TextStyle(fontSize: 16),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Image.network(
                                  "${envEnum.MOON_PHASE_URL}${forecast[index].moonPhase}.png",
                                  // Sem internet: ícone no lugar da fase da lua
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.nightlight_round,
                                        size: 48,
                                        color: Colors.white70,
                                      ),
                                ),
                              ),
                              Text(
                                '${forecast[index].min.toString()}/${forecast[index].max.toString()}°',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
