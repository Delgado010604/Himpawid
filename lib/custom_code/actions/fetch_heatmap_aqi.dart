// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

Future<List<Map<String, dynamic>>> fetchAQIHeatmapPoints(double? centerLat, double? centerLng, double? zoomLevel) async {
  List<Map<String, dynamic>> heatmapPoints = [];

  try {
    final userLat = centerLat ?? FFAppState().latitude;
    final userLng = centerLng ?? FFAppState().longitude;
    final zoom = zoomLevel ?? 12.0;

    if (userLat == 0.0 && userLng == 0.0) {
      // Fallback to default location if no user location
      return _generateSampleHeatmapPoints(37.7749, -122.4194);
    }

    // Generate grid of locations based on zoom level
    final locations = _generateLocationGrid(userLat, userLng, zoom);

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

List<Map<String, double>> _generateLocationGrid(double centerLat, double centerLng, double zoom) {
  // Adjust grid size based on zoom level
  // Higher zoom = smaller area, fewer points
  // Lower zoom = larger area, more points
  int gridSize = zoom >= 12 ? 3 : zoom >= 10 ? 5 : 7; // 3x3, 5x5, or 7x7 grid
  double spacing = 0.01 * (16.0 / zoom); // Adjust spacing based on zoom

  List<Map<String, double>> locations = [];
  int half = gridSize ~/ 2;

  for (int i = -half; i <= half; i++) {
    for (int j = -half; j <= half; j++) {
      locations.add({
        'latitude': centerLat + (i * spacing),
        'longitude': centerLng + (j * spacing),
      });
    }
  }

  return locations;
}

Future<int> _fetchAQIFromAPI(double lat, double lon) async {
  final String openWeatherApiKey = 'e305a2a09e3309305b986b90db6cd155';

  try {
    final aqiUrl = 'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$openWeatherApiKey';
    final response = await http.get(Uri.parse(aqiUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['list'] != null && data['list'].isNotEmpty) {
        final airQualityData = data['list'][0];
        final components = airQualityData['components'];

        // Extract pollutant concentrations (in μg/m³)
        final double pm25 = components['pm2_5']?.toDouble() ?? 0.0;
        final double pm10 = components['pm10']?.toDouble() ?? 0.0;
        final double co = components['co']?.toDouble() ?? 0.0;
        final double no = components['no']?.toDouble() ?? 0.0;
        final double no2 = components['no2']?.toDouble() ?? 0.0;
        final double o3 = components['o3']?.toDouble() ?? 0.0;
        final double so2 = components['so2']?.toDouble() ?? 0.0;
        final double nh3 = components['nh3']?.toDouble() ?? 0.0;

        // Calculate AQI using EPA breakpoints
        final int aqi = _calculateAQI(pm25, pm10, co, no2, so2, o3);
        return aqi;
      }
    } else {
      print('OpenWeatherMap API error: ${response.statusCode} - ${response.body}');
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

// Calculate AQI using EPA breakpoints (simplified version)
int _calculateAQI(double pm25, double pm10, double co, double no2, double so2, double o3) {
  // EPA AQI breakpoints for different pollutants
  // Returns the highest AQI among all pollutants

  int pm25AQI = _calculatePollutantAQI(pm25, [
    {'min': 0.0, 'max': 12.0, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 12.1, 'max': 35.4, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 35.5, 'max': 55.4, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 55.5, 'max': 150.4, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 150.5, 'max': 250.4, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 250.5, 'max': 350.4, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 350.5, 'max': 500.4, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  int pm10AQI = _calculatePollutantAQI(pm10, [
    {'min': 0.0, 'max': 54.0, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 55.0, 'max': 154.0, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 155.0, 'max': 254.0, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 255.0, 'max': 354.0, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 355.0, 'max': 424.0, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 425.0, 'max': 504.0, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 505.0, 'max': 604.0, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  int coAQI = _calculatePollutantAQI(co, [
    {'min': 0.0, 'max': 4.4, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 4.5, 'max': 9.4, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 9.5, 'max': 12.4, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 12.5, 'max': 15.4, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 15.5, 'max': 30.4, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 30.5, 'max': 40.4, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 40.5, 'max': 50.4, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  int no2AQI = _calculatePollutantAQI(no2, [
    {'min': 0.0, 'max': 53.0, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 54.0, 'max': 100.0, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 101.0, 'max': 360.0, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 361.0, 'max': 649.0, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 650.0, 'max': 1249.0, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 1250.0, 'max': 1649.0, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 1650.0, 'max': 2049.0, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  int so2AQI = _calculatePollutantAQI(so2, [
    {'min': 0.0, 'max': 35.0, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 36.0, 'max': 75.0, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 76.0, 'max': 185.0, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 186.0, 'max': 304.0, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 305.0, 'max': 604.0, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 605.0, 'max': 804.0, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 805.0, 'max': 1004.0, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  int o3AQI = _calculatePollutantAQI(o3, [
    {'min': 0.0, 'max': 54.0, 'aqiMin': 0, 'aqiMax': 50},
    {'min': 55.0, 'max': 70.0, 'aqiMin': 51, 'aqiMax': 100},
    {'min': 71.0, 'max': 85.0, 'aqiMin': 101, 'aqiMax': 150},
    {'min': 86.0, 'max': 105.0, 'aqiMin': 151, 'aqiMax': 200},
    {'min': 106.0, 'max': 200.0, 'aqiMin': 201, 'aqiMax': 300},
    {'min': 201.0, 'max': 300.0, 'aqiMin': 301, 'aqiMax': 400},
    {'min': 301.0, 'max': 400.0, 'aqiMin': 401, 'aqiMax': 500},
  ]);

  // Return the highest AQI among all pollutants
  return [pm25AQI, pm10AQI, coAQI, no2AQI, so2AQI, o3AQI].reduce((a, b) => a > b ? a : b);
}

int _calculatePollutantAQI(double concentration, List<Map<String, dynamic>> breakpoints) {
  for (var breakpoint in breakpoints) {
    if (concentration >= breakpoint['min'] && concentration <= breakpoint['max']) {
      double aqiMin = breakpoint['aqiMin'].toDouble();
      double aqiMax = breakpoint['aqiMax'].toDouble();
      double concMin = breakpoint['min'].toDouble();
      double concMax = breakpoint['max'].toDouble();

      return ((aqiMax - aqiMin) / (concMax - concMin) * (concentration - concMin) + aqiMin).round();
    }
  }
  // If concentration exceeds highest breakpoint, return max AQI
  return 500;
}
