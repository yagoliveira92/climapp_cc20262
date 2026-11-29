import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/widgets/weather_icon_widget.dart';
import 'package:flutter/material.dart';

/// Botão flutuante do mapa com o clima da região do usuário. Segue o mesmo
/// estilo da bússola (círculo com gradiente e borda azul) e fica no lado
/// oposto dela. Ao tocar, atualiza o clima.
class FloatingWeatherWidget extends StatelessWidget {
  const FloatingWeatherWidget({
    required this.weather,
    required this.isLoading,
    required this.onTap,
    super.key,
  });

  final WeatherForecastModel? weather;
  final bool isLoading;
  final VoidCallback onTap;

  static const double _size = 76;

  String _tooltip() {
    final WeatherForecastModel? data = weather;
    if (isLoading) return 'Buscando o clima da sua região...';
    if (data == null) {
      return 'Não foi possível obter o clima. Toque para tentar novamente.';
    }
    return '${data.cityName} - ${data.description}. Toque para atualizar.';
  }

  Widget _buildContent() {
    final WeatherForecastModel? data = weather;

    if (isLoading) {
      return const SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: Color(0xFF7693FF),
        ),
      );
    }

    if (data == null) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, color: Colors.white70, size: 30),
          SizedBox(height: 2),
          Text('Tentar', style: TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Imagem do clima (SVG da API; sem internet cai para um ícone)
        WeatherIconWidget(slug: data.conditionSlug, size: 38, fallbackSize: 34),
        Text(
          '${data.temp}°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: _tooltip(),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: Ink(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF00457D), Color(0xFF05051F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: const Color(0xFF7693FF).withValues(alpha: 0.6),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: isLoading ? null : onTap,
            child: Center(child: _buildContent()),
          ),
        ),
      ),
    );
  }
}
