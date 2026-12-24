import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';
import '../utils/theme_provider.dart';
import '../widgets/search_bar.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/glass_container.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  Weather? _weather;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadWeather('Abidjan');
  }

  Future<void> _loadWeather(String city) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.getWeatherByCity(city);
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Ville introuvable. Réessaie avec un autre nom.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadWeatherFromLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      final weather = await _weatherService.getWeatherByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: 'Ma position',
      );
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _loadWeatherFromCoordinates(
      String cityName, double lat, double lon) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.getWeatherByCoordinates(
        latitude: lat,
        longitude: lon,
        cityName: cityName,
      );
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Impossible de charger la météo pour cette ville.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    final gradient = _weather != null
        ? WeatherGradients.getGradient(_weather!.weatherCode,
            isDay: _weather!.isDay)
        : WeatherGradients.getGradient(1, isDay: true);

    return Scaffold(
      body: Stack(
        children: [
          GlassBackground(gradient: gradient, isDark: isDark),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GlassButton(
                        icon: Icons.map_rounded,
                        tooltip: 'Carte météo',
                        onTap: _weather == null
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailsScreen(weather: _weather!),
                                  ),
                                ),
                      ),
                      const Spacer(),
                      Text('Weather App',
                          style: AppTypography.value
                              .copyWith(fontSize: 17, letterSpacing: 0.4)),
                      const Spacer(),
                      GlassButton(
                        icon: isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        tooltip: isDark ? 'Mode clair' : 'Mode sombre',
                        onTap: () =>
                            context.read<ThemeProvider>().toggleTheme(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomSearchBar(
                          onCitySelected: _loadWeatherFromCoordinates,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GlassButton(
                        icon: Icons.my_location_rounded,
                        tooltip: 'Ma position',
                        radius: 26,
                        padding: 15, // même hauteur que la barre de recherche
                        onTap: _loadWeatherFromLocation,
                      ),
                    ],
                  ),
                  Expanded(
                    child: _buildBody(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }

    if (_errorMessage != null) {
      return Center(
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  color: Colors.white, size: 44),
              const SizedBox(height: 14),
              Text(_errorMessage!,
                  textAlign: TextAlign.center, style: AppTypography.condition),
            ],
          ),
        ),
      );
    }

    final weather = _weather!;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 28),
          WeatherCard(weather: weather),
          const SizedBox(height: 32),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Prévisions 5 jours',
              style: AppTypography.label
                  .copyWith(fontSize: 15, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: weather.forecast.length,
              itemBuilder: (context, index) => ForecastCard(
                  forecast: weather.forecast[index], isToday: index == 0),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
