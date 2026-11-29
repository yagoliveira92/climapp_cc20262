import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:climapp_cc20262/src/widgets/cached_svg_image.dart';
import 'package:flutter/material.dart';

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
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Material(
        color: const Color(0x15FFFFFF),
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: CachedSvgImage(
            imageUrl: '${envEnum.IMAGE_URL}$icon.svg',
            width: 50,
            height: 50,
          ),
          titleTextStyle: const TextStyle(fontSize: 20),
          textColor: Colors.white,
          title: Text(cityName, textAlign: TextAlign.center),
          trailing: Text(
            '${temperature.toString()}°C',
            style: const TextStyle(color: Colors.white, fontSize: 25),
          ),
        ),
      ),
    );
  }
}
