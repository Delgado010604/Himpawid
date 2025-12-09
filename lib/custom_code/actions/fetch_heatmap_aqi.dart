// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

Future<List<Map<String, dynamic>>> fetchAQIHeatmapPoints() async {
  List<Map<String, dynamic>> heatmapPoints = [];

  try {
    final userLat = FFAppState().latitude;
    final userLng = FFAppState().longitude;

    if (userLat == 0.0 && userLng == 0.0) {
      // Fallback to default location if no user location
      return _generateSampleHeatmapPoints(37.7749, -122.4194);
    }

    // Generate grid of locations around user's position
    final locations = _generateLocationGrid(userLat, userLng);

    // Fetch real AQI data for each location
    for (final location in locations) {
      final aqi = await _fetchAQIFromAPI(location['latitude']!, location['longitude']!);
      if (aqi > 0) {
        heatmapPoints.add({
          'latitude': location['latitude'],
          'longitude': location['longitude'],
          'aqi': aqi,
        });
      }
      // Add small delay to avoid hitting API rate limits
      await Future.delayed(const Duration(milliseconds: 100));
    }

  } catch (e) {
    print('Error fetching AQI heatmap points: $e');
    // Return empty list on error
    return [];
  }

  return heatmapPoints;
}

List<Map<String, dynamic>> _generateSampleHeatmapPoints(double centerLat, double centerLng) {
  // Generate sample AQI data points around the center location
  // This simulates multiple AQI monitoring stations
  List<Map<String, dynamic>> points = [];

  // Sample AQI values and their locations (simulating monitoring stations)
  final sampleAQIData = [
    {'latitude': centerLat + 0.01, 'longitude': centerLng + 0.01, 'aqi': 25}, // Good - Green
    {'latitude': centerLat - 0.005, 'longitude': centerLng + 0.008, 'aqi': 75}, // Moderate - Yellow
    {'latitude': centerLat + 0.008, 'longitude': centerLng - 0.012, 'aqi': 125}, // Unhealthy - Orange
    {'latitude': centerLat - 0.012, 'longitude': centerLng - 0.005, 'aqi': 175}, // Very Unhealthy - Red
    {'latitude': centerLat + 0.005, 'longitude': centerLng + 0.005, 'aqi': 45}, // Good - Green
    {'latitude': centerLat - 0.008, 'longitude': centerLng + 0.003, 'aqi': 95}, // Moderate - Yellow
    {'latitude': centerLat + 0.003, 'longitude': centerLng - 0.008, 'aqi': 135}, // Unhealthy - Orange
    {'latitude': centerLat - 0.003, 'longitude': centerLng - 0.010, 'aqi': 200}, // Very Unhealthy - Red
    {'latitude': centerLat, 'longitude': centerLng, 'aqi': FFAppState().aqiValue}, // Current user location AQI
  ];

  points.addAll(sampleAQIData);

  return points;
}

List<Map<String, double>> _generateLocationGrid(double centerLat, double centerLng) {
  // Generate a 3x3 grid of locations around the center point
  // Each point is approximately 1-2 km apart (0.01 degrees ~ 1.1 km at equator)
  const double spacing = 0.01; // degrees
  List<Map<String, double>> locations = [];

  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      locations.add({
        'latitude': centerLat + (i * spacing),
        'longitude': centerLng + (j * spacing),
      });
    }
  }

  return locations;
}

Future<int> _fetchAQIFromAPI(double lat, double lon) async {
  const String openWeatherApiKey = 'e305a2a09e3309305b986b90db6cd155';

  try {
    final aqiUrl = 'http://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$openWeatherApiKey';
    final response = await http.get(Uri.parse(aqiUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['list'] != null && data['list'].isNotEmpty) {
        final airQualityData = data['list'][0];
        final int openWeatherAqi = airQualityData['main']['aqi'] ?? 1;

        // Convert OpenWeather AQI (1-5) to approximate EPA scale (0-500)
        int aqi;
        switch (openWeatherAqi) {
          case 1:
            aqi = 25; // Good
            break;
          case 2:
            aqi = 75; // Fair
            break;
          case 3:
            aqi = 125; // Moderate
            break;
          case 4:
            aqi = 175; // Poor
            break;
          case 5:
            aqi = 225; // Very Poor
            break;
          default:
            aqi = 25;
        }

        return aqi;
      }
    } else {
      print('OpenWeather Air Pollution API error: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Error fetching AQI for location ($lat, $lon): $e');
  }

  return 0; // Return 0 on error
}

double _calculateHeatmapWeight(int aqi) {
  // Convert AQI to heatmap weight (0.0 to 1.0)
  // Higher AQI values should have higher intensity
  if (aqi <= 50) {
    // Good - lower intensity
    return 0.3 + (aqi / 50.0) * 0.2; // 0.3 to 0.5
  } else if (aqi <= 100) {
    // Moderate - medium intensity
    return 0.5 + ((aqi - 50) / 50.0) * 0.2; // 0.5 to 0.7
  } else if (aqi <= 150) {
    // Unhealthy - higher intensity
    return 0.7 + ((aqi - 100) / 50.0) * 0.15; // 0.7 to 0.85
  } else {
    // Very Unhealthy - highest intensity
    return 0.85 + ((aqi - 150) / 100.0) * 0.15; // 0.85 to 1.0
  }
}

// Legacy method for backward compatibility - returns empty tile overlay
Future<gmaps.TileOverlay> fetchHeatmapTileOverlay() async {
  // Return empty tile overlay since we're now using heatmap points
  final tileProvider = _EmptyTileProvider();

  final tileOverlay = gmaps.TileOverlay(
    tileOverlayId: const gmaps.TileOverlayId('empty_heatmap'),
    tileProvider: tileProvider,
    transparency: 1.0, // Fully transparent
  );

  return tileOverlay;
}

class _EmptyTileProvider extends gmaps.TileProvider {
  @override
  Future<gmaps.Tile> getTile(int x, int y, int? zoom) async {
    // Return transparent tile
    return gmaps.Tile(256, 256, Uint8List(0));
  }
}
