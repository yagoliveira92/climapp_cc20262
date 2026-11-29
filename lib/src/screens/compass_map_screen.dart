import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../database/city_local_repository.dart';
import '../models/city_local_entity.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../widgets/compass_info_panel_widget.dart';
import '../widgets/compass_status_widgets.dart';
import '../widgets/floating_compass_widget.dart';

class CompassMapScreen extends StatefulWidget {
  const CompassMapScreen({super.key});

  @override
  State<CompassMapScreen> createState() => _CompassMapScreenState();
}

class _CompassMapScreenState extends State<CompassMapScreen> {
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  final CityLocalRepository _localRepository = CityLocalRepository();
  final MapController _mapController = MapController();

  LatLng? _currentPosition;
  double? _temperature;
  String? _cityName;
  String? _weatherDescription;
  bool _isOffline = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLocationAndWeather();
  }

  Future<void> _loadLocationAndWeather() async {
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

      await _loadWeatherForPosition(position);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadWeatherForPosition(LatLng position) async {
    try {
      final weather = await _weatherService.getWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      final parsedName = weather.cityName.isNotEmpty
          ? weather.cityName
          : weather.city;

      await _localRepository.saveCity(
        CityLocalEntity(
          name: parsedName,
          state: 'GPS',
          temp: weather.temp.toDouble(),
          description: weather.description,
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );

      if (!mounted) return;
      setState(() {
        _temperature = weather.temp.toDouble();
        _cityName = parsedName;
        _weatherDescription = weather.description;
        _isOffline = false;
      });
    } catch (_) {
      final cachedCities = await _localRepository.getAllCities();
      if (!mounted || cachedCities.isEmpty) return;

      final gpsCity = cachedCities.firstWhere(
        (c) => c.state == 'GPS',
        orElse: () => cachedCities.first,
      );

      setState(() {
        _temperature = gpsCity.temp;
        _cityName = gpsCity.name;
        _weatherDescription = gpsCity.description;
        _isOffline = true;
      });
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
                onRetry: _loadLocationAndWeather,
              )
            : _CompassMapView(
                mapController: _mapController,
                currentPosition: position!,
                temperature: _temperature,
                cityName: _cityName,
                weatherDescription: _weatherDescription,
                isOffline: _isOffline,
              ),
      ),
    );
  }
}

class _CompassMapView extends StatelessWidget {
  const _CompassMapView({
    required this.mapController,
    required this.currentPosition,
    this.temperature,
    this.cityName,
    this.weatherDescription,
    this.isOffline = false,
  });

  final MapController mapController;
  final LatLng currentPosition;
  final double? temperature;
  final String? cityName;
  final String? weatherDescription;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        final double heading = snapshot.data?.heading ?? 0.0;
        final double? accuracy = snapshot.data?.accuracy;
        final double angleInRadians = heading * (math.pi / 180);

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
                  tileProvider: _CachedTileProvider(),
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: currentPosition,
                      width: 90,
                      height: 90,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform.rotate(
                            angle: angleInRadians,
                            child: const Icon(
                              Icons.navigation,
                              color: Colors.blueAccent,
                              size: 44,
                            ),
                          ),
                          if (temperature != null)
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00457D),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${temperature!.toStringAsFixed(0)}°C',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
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
                temperature: temperature,
                cityName: cityName,
                weatherDescription: weatherDescription,
                isOffline: isOffline,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CachedTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return CachedNetworkImageProvider(
      getTileUrl(coordinates, options),
      headers: headers,
    );
  }
}