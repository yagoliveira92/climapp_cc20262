import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/database/city_local_repository.dart';
import 'package:climapp_cc20262/src/models/weather_forecast_model.dart';
import 'package:climapp_cc20262/src/screens/list_city_screen.dart';
import 'package:climapp_cc20262/src/screens/weather_city_screen.dart';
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
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  final notificationService = NotificationService();
  await notificationService.initialize();
  runApp(const MyApp());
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
          create:
              (context) => ListCityController(
                weatherService: context.read<WeatherService>(),
                deviceInfoService: context.read<DeviceInfoService>(),
                localRepository: context.read<CityLocalRepository>(),
              )..loadCities(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: NotificationService().navigatorKey,
        title: 'Climapp',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          textTheme: GoogleFonts.montserratTextTheme(
            Theme.of(context).textTheme,
          ),
        ),
        home: const WelcomeScreen(),
        onGenerateRoute: (settings) {
          if (settings.name == '/weather') {
            final args = settings.arguments;
            if (args is WeatherForecastModel) {
              return MaterialPageRoute(
                builder: (_) => WeatherCityScreen(weatherForecastModel: args),
              );
            }
            if (args is String) {
              return MaterialPageRoute(
                builder: (_) => _DeepLinkWeatherScreen(cityQuery: args),
              );
            }
          }
          return null;
        },
      ),
    );
  }
}

class _DeepLinkWeatherScreen extends StatelessWidget {
  const _DeepLinkWeatherScreen({required this.cityQuery});

  final String cityQuery;

  @override
  Widget build(BuildContext context) {
    return Consumer<ListCityController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF05051F),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final normalizedQuery = cityQuery.toLowerCase().split(',').first.trim();
        for (final city in controller.allCities) {
          if (city.cityName.toLowerCase().contains(normalizedQuery) ||
              city.city.toLowerCase().contains(normalizedQuery)) {
            return WeatherCityScreen(weatherForecastModel: city);
          }
        }

        return FutureBuilder<List<WeatherForecastModel>>(
          future: context.read<WeatherService>().getWeatherForecast([cityQuery]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Color(0xFF05051F),
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              return WeatherCityScreen(
                weatherForecastModel: snapshot.data!.first,
              );
            }
            return const ListCityScreen();
          },
        );
      },
    );
  }
}
