import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CityTileWidget extends StatelessWidget {
  const CityTileWidget({
    required this.cityName,
    required this.country,
    required this.icon,
    required this.temperature,
    required this.onTap,
    super.key,
  });

  final String cityName;
  final String country;
  final String icon; // Ex: 'clear', 'rain', etc.
  final int temperature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const EnviromentEnum envEnum = EnviromentEnum.constants;

    // Descobrir se é noite (por exemplo, após as 18h ou antes das 6h)
    final hour = DateTime.now().hour;
    final isNight = hour < 6 || hour >= 18;

    // Ajusta o slug do ícone caso seja noite e a API use sufixos como _day / _night
    String adjustedIcon = icon;
    if (icon.contains('clear') || icon.contains('cloud')) {
      if (isNight && !icon.contains('night')) {
        adjustedIcon = '${icon.replaceAll('_day', '')}_night';
      } else if (!isNight && !icon.contains('day')) {
        adjustedIcon = '${icon.replaceAll('_night', '')}_day';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0x15FFFFFF),
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          leading: SvgPicture.network(
            '${envEnum.IMAGE_URL}$adjustedIcon.svg',
            width: 40,
            height: 40,
            placeholderBuilder: (context) => const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            errorBuilder: (_, _, _) =>
            const Icon(Icons.cloud, color: Colors.white70, size: 36),
          ),
          titleTextStyle: const TextStyle(fontSize: 20),
          textColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(cityName),
              const SizedBox(width: 8),
              Text(country, style: const TextStyle(fontSize: 16, color: Colors.white70)),
            ],
          ),
          trailing: Text(
            '${temperature.toString()}°C',
            style: const TextStyle(color: Colors.white, fontSize: 25),
          ),
        ),
      ),
    );
  }
}