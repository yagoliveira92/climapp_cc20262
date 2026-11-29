import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapCompassScreen extends StatefulWidget {
  const MapCompassScreen({super.key});

  @override
  State<MapCompassScreen> createState() => _MapCompassScreenState();
}

class _MapCompassScreenState extends State<MapCompassScreen> {
  final MapController _mapController = MapController();

  StreamSubscription<CompassEvent>? _compassSubscription;

  Position? _currentPosition;
  double? _heading;

  bool _isLoading = true;
  bool _mapReady = false;
  bool _needsSettings = false;
  bool _permissionPermanentlyDenied = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _listenToCompass();
    _loadCurrentLocation();
  }

  // Recebe a direção indicada pela bússola.
  void _listenToCompass() {
    _compassSubscription = FlutterCompass.events?.listen((event) {
      if (!mounted) return;

      final heading = event.heading;

      setState(() {
        _heading = heading;
      });

      if (heading != null && _mapReady) {
        _mapController.rotate(heading);
      }
    });
  }

  // Solicita permissão e obtém a localização atual.
  Future<void> _loadCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _needsSettings = false;
      _permissionPermanentlyDenied = false;
    });

    try {
      // Verifica se o serviço de localização está ativado.
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _needsSettings = true;

        throw Exception(
          'Ative a localização do dispositivo para utilizar o mapa.',
        );
      }

      // Verifica a permissão de localização.
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        _needsSettings = true;
        _permissionPermanentlyDenied = true;

        throw Exception(
          'A permissão de localização foi negada permanentemente. '
          'Libere o acesso nas configurações do aplicativo.',
        );
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Permissão de localização não concedida.');
      }

      // Obtém a posição atual do usuário.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        _currentPosition = position;
      });

      // Centraliza o mapa na localização atual.
      _centerMapOnUser();
    } on TimeoutException {
      _errorMessage =
          'A localização demorou muito para responder. Tente novamente.';
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Centraliza o mapa na posição do usuário.
  void _centerMapOnUser() {
    if (!_mapReady || _currentPosition == null) return;

    final position = LatLng(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    _mapController.move(position, 16);

    if (_heading != null) {
      _mapController.rotate(_heading!);
    }
  }

  // Abre as configurações quando necessário ou atualiza a posição.
  Future<void> _handleLocationButton() async {
    if (_needsSettings) {
      if (_permissionPermanentlyDenied) {
        await Geolocator.openAppSettings();
      } else {
        await Geolocator.openLocationSettings();
      }
    } else {
      await _loadCurrentLocation();
    }
  }

  // Traduz o ângulo da bússola para uma direção.
  String _getCardinalDirection(double heading) {
    const directions = [
      'Norte',
      'Nordeste',
      'Leste',
      'Sudeste',
      'Sul',
      'Sudoeste',
      'Oeste',
      'Noroeste',
    ];

    final normalizedHeading = (heading % 360 + 360) % 360;

    final index = ((normalizedHeading / 45).round()) % 8;

    return directions[index];
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    _mapController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05051F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00457D),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Mapa e Bússola', style: TextStyle(fontSize: 22)),
      ),
      body: Stack(
        children: [
          // MAPA
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(-14.2350, -51.9253),
              initialZoom: 4.5,
              maxZoom: 19,
              onMapReady: () {
                _mapReady = true;
                _centerMapOnUser();
              },
            ),
            children: [
              // Mapa online do OpenStreetMap.
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'br.dev.yago.climapp_cc20262',
              ),

              // Marcador da localização atual.
              if (_currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      width: 55,
                      height: 60,
                      rotate: true,
                      child: const Icon(
                        Icons.navigation,
                        color: Colors.blueAccent,
                        size: 44,
                      ),
                    ),
                  ],
                ),

              // Créditos do mapa.
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // INFORMAÇÃO DA BÚSSOLA.
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              color: const Color(0xFF05051F).withValues(alpha: 0.90),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.explore, color: Colors.white, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Orientação do dispositivo',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _heading == null
                                ? 'Bússola indisponível'
                                : '${_getCardinalDirection(_heading!)} '
                                      '• ${_heading!.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // MENSAGEM DE LOCALIZAÇÃO.
          if (_errorMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 100,
              child: Card(
                color: const Color(0xFF05051F),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_off,
                        color: Colors.white,
                        size: 35,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _handleLocationButton,
                        icon: const Icon(Icons.settings),
                        label: Text(
                          _needsSettings
                              ? 'Abrir configurações'
                              : 'Tentar novamente',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // CARREGAMENTO DA LOCALIZAÇÃO.
          if (_isLoading)
            const Positioned(
              top: 85,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Obtendo localização...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // BOTÃO PARA CENTRALIZAR A LOCALIZAÇÃO.
          Positioned(
            left: 16,
            bottom: 20,
            child: FloatingActionButton.extended(
              heroTag: 'myLocationButton',
              onPressed: _handleLocationButton,
              backgroundColor: const Color(0xFF7693FF),
              foregroundColor: Colors.black,
              icon: const Icon(Icons.my_location),
              label: const Text('Minha localização'),
            ),
          ),
        ],
      ),
    );
  }
}
