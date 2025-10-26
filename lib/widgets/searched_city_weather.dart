import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/constants/app_colors.dart';
import '/constants/text_styles.dart';
import '/providers/get_city_forecast_provider.dart';
import '/utils/get_weather_icons.dart';
// Note: We no longer need to import the Weather model here,
// as we only pass the city name to the detail screen.
// Import the actual WeatherDetailScreen
import '/screens/weather_detail_screen.dart';

class SearchedCityWeather extends ConsumerWidget {
  const SearchedCityWeather({
    super.key,
    required this.cityName,
    required this.onClearSearch,
  });

  final String cityName;
  final VoidCallback onClearSearch;

  // Function to navigate to the detail screen, passing only the cityName
  void _navigateToDetailScreen(BuildContext context, String city) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => WeatherDetailScreen(cityName: city),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider with the searched city name
    final currentWeather = ref.watch(cityForecastProvider(cityName));

    return currentWeather.when(
      data: (weather) {
        // --- Display Logic (now wrapped in an InkWell for tap detection) ---
        return Column(
          children: [
            Material(
              color: AppColors.lightBlue,
              elevation: 12,
              borderRadius: BorderRadius.circular(25.0),
              // Use InkWell for a ripple effect and tap detection
              child: InkWell(
                // Navigate on tap, passing the city name
                onTap: () => _navigateToDetailScreen(context, weather.name),
                borderRadius: BorderRadius.circular(25.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Weather Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${weather.main.temp.round()}°',
                                  style: TextStyles.h2,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  weather.weather[0].description,
                                  style: TextStyles.subtitleText,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                          // Weather Icon
                          Image.asset(
                            getWeatherIcon(weatherCode: weather.weather[0].id),
                            width: 50,
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      // City Name
                      Text(
                        weather.name,
                        style: TextStyles.h2.copyWith(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                      // Add a subtle hint that it's clickable
                      const SizedBox(height: 5),
                      Text(
                        'Tap for details',
                        style: TextStyles.subtitleText.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Button to clear search
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.white),
              ),
              onPressed: onClearSearch,
              child: const Text(
                'Search New City',
                style: TextStyle(color: AppColors.white),
              ),
            )
          ],
        );
      },
      error: (error, stackTrace) {
        // Handle error, especially if the city name is invalid
        return Center(
          child: Column(
            children: [
              Text(
                'Could not find weather for "$cityName". Please try again.',
                style:
                    TextStyles.subtitleText.copyWith(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.white),
                ),
                onPressed: onClearSearch,
                child: const Text(
                  'Back to Famous Cities',
                  style: TextStyle(color: AppColors.white),
                ),
              )
            ],
          ),
        );
      },
      loading: () {
        return Center(
          child: Column(
            children: [
              Text(
                'Fetching weather for $cityName...',
                style: TextStyles.subtitleText,
              ),
              const SizedBox(height: 10),
              const CircularProgressIndicator(color: AppColors.white),
            ],
          ),
        );
      },
    );
  }
}
