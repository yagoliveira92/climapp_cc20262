import 'dart:async';

import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/database/city_local_repository.dart';
import 'package:climapp_cc20262/src/screens/weather_deep_link_screen.dart';
import 'package:climapp_cc20262/src/screens/welcome_screen.dart';
import 'package:climapp_cc20262/src/services/device_info_service.dart';
import 'package:climapp_cc20262/src/services/notification_service.dart';
import 'package:climapp_cc20262/src/services/weather_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("Background Handler ID: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Notificações com o app em segundo plano ou fechado (background/terminated)
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
  // Fora do caminho de inicialização: sem internet o app abre normalmente
  unawaited(_initNotifications());
}

Future<void> _initNotifications() async {
  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('Falha ao iniciar as notificações: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WeatherService>(create: (_) => WeatherService()),
        Provider<DeviceInfoService>(create: (_) => DeviceInfoService()),
        Provider<CityLocalRepository>(create: (_) => CityLocalRepository()),
        ChangeNotifierProvider(
          create: (context) => ListCityController(
            weatherService: context.read<WeatherService>(),
            deviceInfoService: context.read<DeviceInfoService>(),
            localRepository: context.read<CityLocalRepository>(),
          )..loadCities(),
        ),
      ],
      child: MaterialApp(
        // Permite ao NotificationService exibir SnackBar e navegar sem BuildContext
        navigatorKey: NotificationService().navigatorKey,
        title: 'Climapp',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          textTheme: GoogleFonts.montserratTextTheme(
            Theme.of(context).textTheme,
          ),
        ),
        home: const WelcomeScreen(),
        // Deep link das notificações: pushNamed('/weather', arguments: cidade)
        onGenerateRoute: (settings) {
          if (settings.name == '/weather') {
            final city = settings.arguments?.toString() ?? '';
            return MaterialPageRoute(
              builder: (_) => WeatherDeepLinkScreen(cityQuery: city),
            );
          }
          return null;
        },
      ),
    );
  }
}
