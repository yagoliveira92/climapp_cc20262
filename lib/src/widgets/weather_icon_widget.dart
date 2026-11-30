import 'package:climapp_cc20262/src/enums/enviroments_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ícone da condição do tempo. Usa o SVG da API e, sem internet (ou se o
/// download falhar), cai para um ícone do Material equivalente.
class WeatherIconWidget extends StatelessWidget {
  const WeatherIconWidget({
    required this.slug,
    this.size,
    this.fallbackSize = 32,
    super.key,
  });

  final String slug;
  final double? size;
  final double fallbackSize;

  IconData _fallbackIcon() {
    if (slug.contains('storm')) return Icons.flash_on;
    if (slug.contains('rain')) return Icons.water_drop;
    if (slug.contains('snow') || slug.contains('hail')) return Icons.ac_unit;
    if (slug.contains('fog')) return Icons.blur_on;
    if (slug.contains('cloud')) return Icons.cloud;
    if (slug.contains('night')) return Icons.nightlight_round;
    return Icons.wb_sunny;
  }

  @override
  Widget build(BuildContext context) {
    const EnviromentEnum envEnum = EnviromentEnum.constants;
    final Widget fallback = Icon(
      _fallbackIcon(),
      color: Colors.white,
      size: fallbackSize,
    );

    // Registros antigos do cache não têm o slug da condição
    if (slug.isEmpty) return fallback;

    return SvgPicture.network(
      '${envEnum.IMAGE_URL}$slug.svg',
      width: size,
      height: size,
      placeholderBuilder: (context) => fallback,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
