import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/weather_forecast_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../widgets/compass_info_panel_widget.dart';
import '../widgets/compass_status_widgets.dart';
import '../widgets/compass_user_marker_widget.dart';
import '../widgets/floating_compass_widget.dart';
import '../widgets/floating_weather_widget.dart';

class CompassMapScreen extends StatefulWidget {
  const CompassMapScreen({super.key});

  @override
  State<CompassMapScreen> createState() => _CompassMapScreenState();
}

class _CompassMapScreenState extends State<CompassMapScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  LatLng? _currentPosition;
  bool _isLoading = true;
  String? _errorMessage;

  // Clima da região onde o usuário está (consultado pelas coordenadas)
  WeatherForecastModel? _regionWeather;
  bool _isWeatherLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.determinePosition();
      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });
      _loadRegionWeather(position);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadRegionWeather(LatLng position) async {
    final weatherService = context.read<WeatherService>();
    setState(() => _isWeatherLoading = true);

    try {
      final weather = await weatherService.getWeatherByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;

      setState(() {
        _regionWeather = weather;
        _isWeatherLoading = false;
      });
    } catch (e) {
      // Mantém o último clima obtido (se houver); sem ele o botão mostra "Tentar"
      debugPrint('Falha ao obter o clima da região: $e');
      if (!mounted) return;

      setState(() => _isWeatherLoading = false);
    }
  }

  void _recenterMap() {
    final position = _currentPosition;
    if (position != null) {
      _mapController.move(position, 16.0);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = _currentPosition;

    return Scaffold(
      backgroundColor: const Color(0xFF05051F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00457D),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Navegação e Sensores',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (position != null && !_isLoading)
            IconButton(
              onPressed: _recenterMap,
              tooltip: 'Centralizar na minha localização',
              icon: const Icon(Icons.my_location, color: Colors.white),
            ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFF00457D), Color(0xFF05051F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const CompassLoadingWidget()
            : _errorMessage != null
            ? CompassErrorWidget(
                errorMessage: _errorMessage!,
                onRetry: _loadLocation,
              )
            : _CompassMapView(
                mapController: _mapController,
                currentPosition: position!,
                weather: _regionWeather,
                isWeatherLoading: _isWeatherLoading,
                onWeatherTap: () => _loadRegionWeather(position),
              ),
      ),
    );
  }
}

class _CompassMapView extends StatelessWidget {
  const _CompassMapView({
    required this.mapController,
    required this.currentPosition,
    required this.weather,
    required this.isWeatherLoading,
    required this.onWeatherTap,
  });

  final MapController mapController;
  final LatLng currentPosition;
  final WeatherForecastModel? weather;
  final bool isWeatherLoading;
  final VoidCallback onWeatherTap;

  @override
  Widget build(BuildContext context) {
    final Stream<CompassEvent>? compassStream = FlutterCompass.events;

    // Aparelho sem sensor de bússola: o mapa continua funcionando
    if (compassStream == null) {
      return _buildMap(
        heading: 0.0,
        accuracy: null,
        notice: 'Bússola indisponível neste dispositivo',
      );
    }

    return StreamBuilder<CompassEvent>(
      stream: compassStream,
      builder: (context, snapshot) {
        final double? rawHeading = snapshot.data?.heading;

        return _buildMap(
          heading: rawHeading ?? 0.0,
          accuracy: snapshot.data?.accuracy,
          notice: rawHeading == null ? 'Aguardando sinal da bússola...' : null,
        );
      },
    );
  }

  Widget _buildMap({
    required double heading,
    required double? accuracy,
    String? notice,
  }) {
    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: currentPosition,
            initialZoom: 16.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'br.dev.yago.climapp_cc20262',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: currentPosition,
                  width: 64,
                  height: 64,
                  // Seta que gira conforme a direção apontada pela bússola
                  child: CompassUserMarkerWidget(heading: heading),
                ),
              ],
            ),
          ],
        ),
        if (notice != null)
          Positioned(
            top: 104,
            left: 16,
            right: 16,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CompassNoticeWidget(message: notice),
            ),
          ),
        Positioned(
          top: 16,
          left: 16,
          child: FloatingWeatherWidget(
            weather: weather,
            isLoading: isWeatherLoading,
            onTap: onWeatherTap,
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: FloatingCompassWidget(heading: heading),
        ),
        Positioned(
          bottom: 24,
          left: 16,
          right: 16,
          child: CompassInfoPanelWidget(
            position: currentPosition,
            heading: heading,
            accuracy: accuracy,
          ),
        ),
      ],
    );
  }
}
