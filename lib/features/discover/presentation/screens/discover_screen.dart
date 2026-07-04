import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/google_map_widget.dart';
import '../widgets/weather_overlay.dart';
import '../widgets/discover_search_bar.dart';
import '../widgets/weather_badge.dart';
import '../widgets/city_score_card.dart';
import '../widgets/floating_buttons.dart';
import '../widgets/marker_bottom_sheet.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Stack(
        children: [
          // 1. Google Map
          GoogleMapWidget(),

          // 2. Living City Weather Overlay Layer (does not intercept touches)
          WeatherOverlay(),

          // 3. Floating top Search Bar and Filter row
          Positioned(
            top: 48.0,
            left: 0,
            right: 0,
            child: DiscoverSearchBar(),
          ),

          // 4. Living City Environment Badges (Weather & Vitality Score)
          Positioned(
            top: 164.0,
            left: 16.0,
            child: Row(
              children: [
                WeatherBadge(),
                SizedBox(width: 8.0),
                CityScoreCard(),
              ],
            ),
          ),

          // 5. Floating map control buttons
          FloatingButtons(),

          // 6. Selected marker details Bottom Sheet
          MarkerBottomSheet(),
        ],
      ),
    );
  }
}
