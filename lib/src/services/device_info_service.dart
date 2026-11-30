import 'package:flutter/services.dart';

class DeviceInfoService {
  static const MethodChannel _channel = MethodChannel(
    'br.dev.yago.climapp/device',
  );

  static const String defaultCountry = 'Unknown';

  Future<String> getDeviceCountry() async {
    try {
      final String? countryCode = await _channel.invokeMethod<String>(
        'getDeviceCountry',
      );
      if (countryCode == null || countryCode.trim().isEmpty) {
        return defaultCountry;
      }
      return countryCode;
    } on PlatformException {
      return defaultCountry;
    } on MissingPluginException {
      // Plataforma sem handler nativo para o canal (ex.: iOS, web)
      return defaultCountry;
    }
  }
}
