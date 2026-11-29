import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/widgets/cached_svg_image.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
    // Ignora hoje e mantém somente os dias seguintes.
    final futureForecast = widget.weatherForecastModel.forecast
        .skip(1)
        .toList();

    // Monta o card de previsão de um dia.
    Widget buildForecastCard(int index) {
      final forecast = futureForecast[index];

      return Container(
        padding: EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Color(0xFF05051F).withValues(alpha: 0.85),
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              forecast.weekday,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: .w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '(${forecast.date})',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: CachedNetworkImage(
                imageUrl: "${envEnum.MOON_PHASE_URL}${forecast.moonPhase}.png",
                width: 70,
                height: 70,
                fit: BoxFit.contain,
                placeholder: (context, url) => const SizedBox(
                  width: 70,
                  height: 70,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image,
                  color: Colors.white70,
                  size: 40,
                ),
              ),
            ),
            Text(
              '${forecast.min}/${forecast.max}°',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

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
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              // CARD PRINCIPAL: PREVISÃO DE HOJE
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
                    CachedSvgImage(
                      imageUrl:
                          '${envEnum.IMAGE_URL}${widget.weatherForecastModel.conditionSlug}.svg',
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
                            "${widget.weatherForecastModel.forecast[0].min}°/${widget.weatherForecastModel.forecast[0].max}°",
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

              // PREVISÃO DOS PRÓXIMOS DIAS
              if (futureForecast.isEmpty)
                SizedBox(
                  height: 150,
                  child: Center(
                    child: Text(
                      'Não há previsão para os próximos dias.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                )
              else if (futureForecast.length == 1)
                SizedBox(
                  height: 250,
                  child: Center(
                    child: SizedBox(
                      width: 200,
                      height: 250,
                      child: buildForecastCard(0),
                    ),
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
                      futureForecast.length,
                      (int index) => buildForecastCard(index),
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
