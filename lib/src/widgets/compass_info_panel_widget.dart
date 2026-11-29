import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class CompassInfoPanelWidget extends StatelessWidget {
  const CompassInfoPanelWidget({
    required this.position,
    required this.heading,
    required this.accuracy,
    this.temperature,
    this.cityName,
    this.weatherDescription,
    this.isOffline = false,
    super.key,
  });

  final LatLng position;
  final double heading;
  final double? accuracy;
  final double? temperature;
  final String? cityName;
  final String? weatherDescription;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            const Color(0xFF00457D).withValues(alpha: 0.95),
            const Color(0xFF05051F).withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(
          color: const Color(0xFF4463D5).withValues(alpha: 0.7),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (temperature != null) ...[
            _WeatherHeaderRow(
              temperature: temperature!,
              cityName: cityName,
              description: weatherDescription,
              isOffline: isOffline,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              _HeadingBadge(heading: heading),
              const SizedBox(width: 12),
              Expanded(child: _CoordinatesCard(position: position)),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherHeaderRow extends StatelessWidget {
  const _WeatherHeaderRow({
    required this.temperature,
    this.cityName,
    this.description,
    this.isOffline = false,
  });

  final double temperature;
  final String? cityName;
  final String? description;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x18FFFFFF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.thermostat, color: Colors.amberAccent, size: 26),
          const SizedBox(width: 8),
          Text(
            '${temperature.toStringAsFixed(0)}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (cityName != null && cityName!.isNotEmpty)
                  Text(
                    cityName!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (description != null && description!.isNotEmpty)
                  Text(
                    description!,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (isOffline)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orangeAccent, width: 1),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off, color: Colors.orangeAccent, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Offline',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HeadingBadge extends StatelessWidget {
  const _HeadingBadge({required this.heading});

  final double heading;

  static const List<String> _directions = [
    'N',
    'NE',
    'L',
    'SE',
    'S',
    'SO',
    'O',
    'NO',
  ];

  @override
  Widget build(BuildContext context) {
    final double normalizedHeading = (heading % 360 + 360) % 360;
    final int directionIndex = ((normalizedHeading + 22.5) ~/ 45) % 8;
    final String cardinal = _directions[directionIndex];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF4463D5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.explore_outlined, color: Colors.white, size: 24),
          const SizedBox(width: 8),
          Text(
            '${normalizedHeading.toStringAsFixed(0)}° $cardinal',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordinatesCard extends StatelessWidget {
  const _CoordinatesCard({required this.position});

  final LatLng position;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x15FFFFFF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coordenadas',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            '${position.latitude.toStringAsFixed(4)}, '
            '${position.longitude.toStringAsFixed(4)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}