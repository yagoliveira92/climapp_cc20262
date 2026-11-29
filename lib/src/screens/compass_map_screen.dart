import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/location_service.dart';
import '../widgets/compass_info_panel_widget.dart';
import '../widgets/compass_status_widgets.dart';
import '../widgets/compass_user_marker_widget.dart';
import '../widgets/floating_compass_widget.dart';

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

  StreamSubscription<CompassEvent>? _compassSubscription;
  double _currentHeading = 0.0;
  double? _accuracy;
  bool _isMapRotatingWithCompass = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _initCompass();
  }

  void _initCompass() {
    _compassSubscription = FlutterCompass.events?.listen((event) {
      final rawHeading = event.heading;
      if (rawHeading != null) {
        setState(() {
          _accuracy = event.accuracy;
          // Normalização e tratamento do caminho mais curto (shortest path) para evitar saltos em 360°/0°
          double diff = (rawHeading - _currentHeading) % 360;
          if (diff < 0) diff += 360;
          if (diff > 180) diff -= 360;

          // Suavização: ignorar variações menores que 1 grau para evitar trepidação
          if (diff.abs() >= 1.0) {
            _currentHeading = (_currentHeading + diff * 0.3) % 360;
            if (_currentHeading < 0) _currentHeading += 360;

            if (_isMapRotatingWithCompass) {
              try {
                _mapController.rotate(-_currentHeading);
              } catch (_) {}
            }
          }
        });
      }
    });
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
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _recenterMap() {
    final position = _currentPosition;
    if (position != null) {
      _mapController.move(position, 16.0);
      if (_isMapRotatingWithCompass) {
        try {
          _mapController.rotate(-_currentHeading);
        } catch (_) {}
      } else {
        try {
          _mapController.rotate(0);
        } catch (_) {}
      }
    }
  }

  void _toggleMapRotationMode() {
    setState(() {
      _isMapRotatingWithCompass = !_isMapRotatingWithCompass;
      if (!_isMapRotatingWithCompass) {
        try {
          _mapController.rotate(0);
        } catch (_) {}
      } else {
        try {
          _mapController.rotate(-_currentHeading);
        } catch (_) {}
      }
    });
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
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
          if (position != null && !_isLoading) ...[
            IconButton(
              onPressed: _toggleMapRotationMode,
              tooltip: _isMapRotatingWithCompass
                  .toString()
                  .contains('true') // just tooltip condition
                  ? (_isMapRotatingWithCompass
                      ? 'Desativar rotação do mapa'
                      : 'Ativar rotação do mapa')
                  : 'Ativar rotação do mapa',
              icon: Icon(
                _isMapRotatingWithCompass ? Icons.explore : Icons.explore_outlined,
                color: _isMapRotatingWithCompass ? Colors.amberAccent : Colors.white,
              ),
            ),
            IconButton(
              onPressed: _recenterMap,
              tooltip: 'Centralizar na minha localização',
              icon: const Icon(Icons.my_location, color: Colors.white),
            ),
          ],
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
                heading: _currentHeading,
                accuracy: _accuracy,
                isMapRotatingWithCompass: _isMapRotatingWithCompass,
              ),
      ),
    );
  }
}

class _CompassMapView extends StatelessWidget {
  const _CompassMapView({
    required this.mapController,
    required this.currentPosition,
    required this.heading,
    required this.accuracy,
    required this.isMapRotatingWithCompass,
  });

  final MapController mapController;
  final LatLng currentPosition;
  final double heading;
  final double? accuracy;
  final bool isMapRotatingWithCompass;

  @override
  Widget build(BuildContext context) {
    // Se o mapa rotaciona com a bússola, a seta do marcador fica fixa apontando para cima (0).
    // Se o mapa fica fixo com o norte para cima, a seta do marcador rotaciona com o heading atual.
    final double markerHeading = isMapRotatingWithCompass ? 0.0 : heading;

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
                  width: 60,
                  height: 60,
                  rotate: true,
                  child: CompassUserMarkerWidget(heading: markerHeading),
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
          ),
        ),
      ],
    );
  }
}
