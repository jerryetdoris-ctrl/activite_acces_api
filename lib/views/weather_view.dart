import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/weather_controller.dart';
import '../models/weather_model.dart';
import '../utils/weather_utils.dart';
import '../widgets/weather_widgets.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Couleurs actuelles du dégradé de fond
  List<Color> _gradientColors = [
    const Color(0xFF2C5F8A),
    const Color(0xFF4A90D9),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String city) {
    if (city.trim().isEmpty) return;
    FocusScope.of(context).unfocus(); // Fermer le clavier
    context.read<WeatherController>().fetchWeather(city);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherController>(
      builder: (context, controller, child) {
        // On met à jour les couleurs du dégradé quand on a des données
        if (controller.hasData && controller.weather != null) {
          final newColors =
              WeatherUtils.getGradientColors(controller.weather!.iconCode);
          if (newColors != _gradientColors) {
            _gradientColors = newColors;
            // On lance l'animation de fondu quand on reçoit de nouvelles données
            _fadeController.forward(from: 0);
          }
        }

        return Scaffold(
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _gradientColors,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // En-tête
                  _buildHeader(controller),

                  // Zone de recherche
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: WeatherSearchBar(
                      controller: _searchController,
                      onSearch: _onSearch,
                      suggestions: controller.searchHistory,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Bouton "Obtenir la météo"
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () => _onSearch(_searchController.text),
                        icon: const Icon(Icons.search),
                        label: const Text('Obtenir la météo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Zone centrale qui change selon l'état
                  Expanded(
                    child: _buildBody(controller),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(WeatherController controller) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Text('⭐', style: TextStyle(fontSize: 22)),
              SizedBox(width: 8),
              Text(
                'Application Météo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (controller.hasData)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => _onSearch(_searchController.text),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(WeatherController controller) {
    switch (controller.status) {
      case WeatherStatus.initial:
        return const WeatherInitialWidget();

      case WeatherStatus.loading:
        return const WeatherLoadingWidget();

      case WeatherStatus.error:
        return WeatherErrorWidget(
          message: controller.errorMessage,
          onRetry: () => _onSearch(_searchController.text),
        );

      case WeatherStatus.success:
        if (controller.weather == null) return const WeatherInitialWidget();
        return FadeTransition(
          opacity: _fadeAnimation,
          child: _WeatherDataView(weather: controller.weather!),
        );
    }
  }
}

/// Vue complète des données météo — affiché quand on a un résultat
class _WeatherDataView extends StatelessWidget {
  final WeatherModel weather;

  const _WeatherDataView({required this.weather});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Section principale
          _buildMainSection(),

          const SizedBox(height: 16),

          // Grille de détails (2 colonnes)
          _buildDetailsGrid(),

          const SizedBox(height: 16),

          // Lever / coucher du soleil
          _buildSunSection(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMainSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Ville et pays
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 18),
              const SizedBox(width: 4),
              Text(
                '${weather.cityName}, ${weather.country}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Date
          Text(
            WeatherUtils.capitalize(WeatherUtils.formatDate(DateTime.now())),
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          // Emoji + Température
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                WeatherUtils.getWeatherEmoji(weather.iconCode),
                style: const TextStyle(fontSize: 60),
              ),
              const SizedBox(width: 16),
              Text(
                WeatherUtils.formatTemp(weather.temperature),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),

          // Ressenti
          Text(
            'Ressenti ${WeatherUtils.formatTemp(weather.feelsLike)}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
          ),

          const SizedBox(height: 8),

          // Description
          Text(
            WeatherUtils.capitalize(weather.description),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          // Min / Max
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_downward, color: Colors.lightBlueAccent, size: 16),
              Text(
                ' Min ${WeatherUtils.formatTemp(weather.tempMin)}',
                style: const TextStyle(color: Colors.lightBlueAccent, fontSize: 14),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.arrow_upward, color: Colors.orangeAccent, size: 16),
              Text(
                ' Max ${WeatherUtils.formatTemp(weather.tempMax)}',
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, duration: 500.ms).fadeIn();
  }

  Widget _buildDetailsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        WeatherDetailCard(
          icon: Icons.water_drop,
          label: 'Humidité',
          value: '${weather.humidity}%',
          iconColor: Colors.lightBlueAccent,
        ),
        WeatherDetailCard(
          icon: Icons.air,
          label: 'Vent',
          value:
              '${weather.windSpeed.toStringAsFixed(1)} m/s ${WeatherUtils.degreeToDirection(weather.windDegree)}',
          iconColor: Colors.greenAccent,
        ),
        WeatherDetailCard(
          icon: Icons.compress,
          label: 'Pression',
          value: '${weather.pressure} hPa',
          iconColor: Colors.purpleAccent,
        ),
        WeatherDetailCard(
          icon: Icons.visibility,
          label: 'Visibilité',
          value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
          iconColor: Colors.yellowAccent,
        ),
      ],
    ).animate().slideY(begin: 0.3, delay: 200.ms, duration: 500.ms).fadeIn();
  }

  Widget _buildSunSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text('🌅', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 4),
              Text(
                WeatherUtils.formatTime(weather.sunrise),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Lever du soleil',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Container(
            width: 1,
            height: 60,
            color: Colors.white.withOpacity(0.3),
          ),
          Column(
            children: [
              const Text('🌇', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 4),
              Text(
                WeatherUtils.formatTime(weather.sunset),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Coucher du soleil',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, delay: 400.ms, duration: 500.ms).fadeIn();
  }
}
