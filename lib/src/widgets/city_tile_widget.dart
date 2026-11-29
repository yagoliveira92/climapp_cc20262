import 'package:climapp_cc20262/src/widgets/weather_icon_widget.dart';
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
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF15FFFFFF),
        borderRadius: BorderRadius.circular(15),
      ),
      margin: .symmetric(vertical: 10),
      child: ListTile(
        onTap: onTap,
        leading: WeatherIconWidget(slug: icon),
        titleTextStyle: TextStyle(fontSize: 20),
        textColor: Colors.white,
        title: Text(cityName, textAlign: .center),
        trailing: Text(
          '${temperature.toString()}°C',
          style: TextStyle(color: Colors.white, fontSize: 25),
        ),
      ),
    );
  }
}
