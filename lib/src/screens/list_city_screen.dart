import 'package:climapp_cc20262/src/controller/list_city_controller.dart';
import 'package:climapp_cc20262/src/screens/compass_map_screen.dart';
import 'package:climapp_cc20262/src/screens/weather_city_screen.dart';
import 'package:climapp_cc20262/src/widgets/city_tile_widget.dart';
import 'package:climapp_cc20262/src/widgets/country_badge_widget.dart';
import 'package:climapp_cc20262/src/widgets/error_message_widget.dart';
import 'package:climapp_cc20262/src/widgets/offline_banner_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListCityScreen extends StatefulWidget {
  const ListCityScreen({super.key});

  @override
  State<ListCityScreen> createState() => _ListCityScreenState();
}

class _ListCityScreenState extends State<ListCityScreen> {
  final TextEditingController textController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CompassMapScreen()),
          );
        },
        label: const Text('Ver mapa'),
        icon: const Icon(Icons.explore),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFF00457D), Color(0xFF05051F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              const SizedBox(height: 25),
              Consumer<ListCityController>(
                builder: (context, controller, child) {
                  if (controller.isLoading) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CountryBadgeWidget(
                      label: controller.deviceCountryLabel,
                    ),
                  );
                },
              ),
              TextField(
                style: const TextStyle(color: Colors.white),
                controller: textController,
                onChanged: (query) {
                  context.read<ListCityController>().filterCities(query);
                },
                decoration: const InputDecoration(
                  fillColor: Color(0x15FFFFFF),
                  filled: true,
                  hintText: 'Digite uma cidade',
                  hintStyle: TextStyle(color: Colors.white),
                  suffixIcon: Icon(Icons.search, color: Colors.white),
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: Consumer<ListCityController>(
                  builder: (context, controller, child) {
                    if (controller.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.allCities.isEmpty) {
                      return ErrorMessageWidget(
                        message: controller.errorMessage.isNotEmpty
                            ? controller.errorMessage
                            : 'Nenhuma cidade disponível no momento.',
                        onRetry: controller.loadCities,
                      );
                    }
                    return Column(
                      children: [
                        // Dados vindos do SQLite quando a API não responde
                        if (controller.isOfflineMode)
                          OfflineBannerWidget(
                            lastSync: controller.lastSync,
                            onRefresh: controller.loadCities,
                          ),
                        Expanded(
                          child: controller.filteredCities.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Nenhuma cidade encontrada.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: controller.filteredCities.length,
                                  itemBuilder: (context, index) {
                                    final city =
                                        controller.filteredCities[index];
                                    return CityTileWidget(
                                      cityName: city.cityName,
                                      icon: city.conditionSlug,
                                      temperature: city.temp,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                WeatherCityScreen(
                                                  weatherForecastModel: city,
                                                ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
