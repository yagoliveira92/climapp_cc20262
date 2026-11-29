import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CityTileWidget extends StatelessWidget {
  const CityTileWidget({
    required this.cityName,
    required this.icon,
    required this.temperature,
    required this.onTap,
    super.key,
  });

  final String cityName;
  final String icon;
  final int temperature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const EnviromentEnum envEnum = EnviromentEnum.constants;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF15FFFFFF),
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        onTap: onTap,
        leading: icon.isEmpty
            ? const Icon(
                Icons.cloud_queue,
                color: Colors.amberAccent,
                size: 32,
              )
            : SvgPicture.network(
                '${envEnum.IMAGE_URL}$icon.svg',
                width: 32,
                height: 32,
                placeholderBuilder: (_) => const Icon(
                  Icons.cloud_queue,
                  color: Colors.white70,
                  size: 32,
                ),
                errorBuilder: (_, _, _) => const Icon(
                  Icons.cloud_queue,
                  color: Colors.amberAccent,
                  size: 32,
                ),
              ),
        titleTextStyle: const TextStyle(fontSize: 20),
        textColor: Colors.white,
        title: Text(cityName, textAlign: TextAlign.center),
        trailing: Text(
          '${temperature.toString()}°C',
          style: const TextStyle(color: Colors.white, fontSize: 25),
        ),
      ),
    );
  }
}