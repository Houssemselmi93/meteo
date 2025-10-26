import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod

import '/constants/app_colors.dart';
import '/constants/text_styles.dart';
import '/views/famous_cities_weather.dart';
import '/views/gradient_container.dart';
import '/widgets/round_text_field.dart';
// Import the new widget to display the searched city weather
import '/widgets/searched_city_weather.dart';

// Change to ConsumerStatefulWidget to use Riverpod
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _searchController;
  // State variable to hold the city name for which to display weather
  String? _searchedCity;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Function to trigger weather search
  void _searchWeather() {
    final cityName = _searchController.text.trim();
    if (cityName.isNotEmpty) {
      // Clear any previous weather result cache if you wish,
      // but the FutureProvider.family handles this automatically
      // when the argument changes.
      setState(() {
        _searchedCity = cityName;
      });
      // Optionally unfocus to hide the keyboard
      FocusScope.of(context).unfocus();
    }
  }

  // Widget to conditionally display famous cities or the search result
  Widget _buildWeatherDisplay() {
    if (_searchedCity == null || _searchedCity!.isEmpty) {
      // Display famous cities weather when no city is searched
      return const FamousCitiesWeather();
    } else {
      // Display the actual weather result for the searched city
      return SearchedCityWeather(
        cityName: _searchedCity!,
        onClearSearch: () {
          // Function to clear the search and return to famous cities view
          setState(() {
            _searchedCity = null;
            _searchController.clear();
          });
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientContainer(
      children: [
        // Page title
        const Align(
          alignment: Alignment.center,
          child: Text(
            'Pick Location',
            style: TextStyles.h1,
          ),
        ),

        const SizedBox(height: 20),

        // Page subtitle
        const Text(
          'Find the area or city that you want to know the detailed weather info at this time',
          style: TextStyles.subtitleText,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 40),

        // Pick location row
        Row(
          children: [
            // Choose city text field
            Expanded(
              child: RoundTextField(
                controller: _searchController,
                onSubmitted: (_) => _searchWeather(),
              ),
            ),
            const SizedBox(width: 15),

            // Location Icon updated to trigger search on tap
            LocationIcon(onTap: _searchWeather),
          ],
        ),

        const SizedBox(height: 30),

        // Conditionally display weather results or famous cities
        _buildWeatherDisplay(),
      ],
    );
  }
}

class LocationIcon extends StatelessWidget {
  final VoidCallback onTap;

  const LocationIcon({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        width: 55,
        decoration: BoxDecoration(
          color: AppColors.accentBlue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.location_on_outlined,
          color: AppColors.grey,
        ),
      ),
    );
  }
}
