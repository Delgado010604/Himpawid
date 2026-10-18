// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'dart:typed_data';
import 'package:http/http.dart' as http;

Future<gmaps.TileOverlay> createAQIHeatmapOverlay(List<Map<String, dynamic>> aqiDataPoints) async {
  // Create tile provider that fetches AQI tiles from AQICN
  final tileProvider = _AQITileProvider();

  // Create tile overlay
  final tileOverlay = gmaps.TileOverlay(
    tileOverlayId: const gmaps.TileOverlayId('aqi_heatmap'),
    tileProvider: tileProvider,
    transparency: 0.6, // Adjust transparency for overlay effect
  );

  return tileOverlay;
}

class _AQITileProvider extends gmaps.TileProvider {
  final String apiKey = 'e305a2a09e3309305b986b90db6cd155';

  @override
  Future<gmaps.Tile> getTile(int x, int y, int? zoom) async {
    try {
      // Construct OpenWeatherMap tile URL
      final url = 'https://tile.openweathermap.org/map/aqi_new/$zoom/$x/$y.png?appid=$apiKey';

      // Fetch tile from OpenWeatherMap API
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Return the tile data directly
        return gmaps.Tile(256, 256, response.bodyBytes);
      } else {
        // Return transparent tile on API error
        return gmaps.Tile(256, 256, Uint8List(0));
      }
    } catch (e) {
      // Return transparent tile on network error
      return gmaps.Tile(256, 256, Uint8List(0));
    }
  }
}
