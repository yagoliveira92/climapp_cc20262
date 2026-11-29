import 'package:cached_network_image/cached_network_image.dart';
import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WeatherCityScreen extends StatefulWidget {
  const WeatherCityScreen({
    required this.weatherForecastModel,
    this.isOffline = false,
    super.key,
  });

  final WeatherForecastModel weatherForecastModel;
  final bool isOffline;

  @override
  State<WeatherCityScreen> createState() => _WeatherCityScreenState();
}

class _WeatherCityScreenState extends State<WeatherCityScreen> {
  EnviromentEnum envEnum = EnviromentEnum.constants;
  final CarouselController _controller = CarouselController();

  @override
  Widget build(BuildContext context) {
    final hasForecast = widget.weatherForecastModel.forecast.isNotEmpty;

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF05051F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00457D),
        centerTitle: true,
        title: Text(
          widget.weatherForecastModel.cityName,
          style: const TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFF00457D), Color(0xFF05051F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF4463D5),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Hoje: ${widget.weatherForecastModel.date}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.isOffline ||
                        widget.weatherForecastModel.conditionSlug.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Icon(
                          Icons.wb_sunny_outlined,
                          color: Colors.amberAccent,
                          size: 64,
                        ),
                      )
                    else
                      SvgPicture.network(
                        '${envEnum.IMAGE_URL}${widget.weatherForecastModel.conditionSlug}.svg',
                        height: 64,
                        width: 64,
                        placeholderBuilder: (_) => const Icon(
                          Icons.wb_sunny_outlined,
                          color: Colors.amberAccent,
                          size: 64,
                        ),
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.wb_sunny_outlined,
                          color: Colors.amberAccent,
                          size: 64,
                        ),
                      ),
                    Text(
                      '${widget.weatherForecastModel.temp}°',
                      style: const TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.weatherForecastModel.description,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 20),
                    if (hasForecast)
                      Row(
                        children: [
                          const Icon(
                            Icons.thermostat,
                            color: Colors.redAccent,
                            size: 33,
                          ),
                          const Text(
                            "Min/Max:",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 21,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              "${widget.weatherForecastModel.forecast[0].min}°/${widget.weatherForecastModel.forecast[0].max}°",
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 21),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (hasForecast)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 250),
                  child: CarouselView(
                    controller: _controller,
                    itemExtent: 200,
                    shrinkExtent: 200,
                    children: List<Widget>.generate(
                      widget.weatherForecastModel.forecast.length,
                      (int index) {
                        final dayForecast =
                            widget.weatherForecastModel.forecast[index];
                        return Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFF05051F)
                                .withValues(alpha: 0.85),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dayForecast.weekday,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '(${dayForecast.date})',
                                style: const TextStyle(fontSize: 16),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: CachedNetworkImage(
                                  imageUrl:
                                      "${envEnum.MOON_PHASE_URL}${dayForecast.moonPhase}.png",
                                  height: 48,
                                  width: 48,
                                  placeholder: (context, url) => const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(
                                    Icons.nightlight_round,
                                    color: Colors.amberAccent,
                                    size: 40,
                                  ),
                                ),
                              ),
                              Text(
                                '${dayForecast.min}/${dayForecast.max}°',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}