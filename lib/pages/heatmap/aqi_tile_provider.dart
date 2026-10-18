import 'dart:async';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

/// AQI Tile Provider for smooth heatmap rendering
class AQITileProvider implements gmaps.TileProvider {
  // AQI cache for tile provider
  static Map<String, int> aqiCache = {};

  // Industry-standard AQI color mapping
  static const Map<int, Color> aqiColors = {
    0: Color(0xFF00E400),    // Good - Green
    25: Color(0xFFFFFF00),   // Fair - Yellow
    75: Color(0xFFFF7E00),   // Moderate - Orange
    125: Color(0xFFFF0000),  // Poor - Red
    175: Color(0xFF8F3F97),  // Very Poor - Purple
    250: Color(0xFF7E0023),  // Hazardous - Maroon
  };

  /// Hyperbolic sine function (not available in dart:math)
  double _sinh(double x) {
    return (math.exp(x) - math.exp(-x)) / 2.0;
  }

  @override
  Future<gmaps.Tile> getTile(int x, int y, int? zoom) async {
    if (zoom == null) {
      // Return transparent tile if zoom is null
      return gmaps.Tile(256, 256, Uint8List(0));
    }

    try {
      // Calculate the bounds of this tile
      final bounds = _tileBounds(x, y, zoom);

      // Get AQI data for this tile area
      final aqiData = await _getAQIDataForTile(bounds, zoom);

      if (aqiData.isEmpty) {
        // Return transparent tile if no data
        return gmaps.Tile(256, 256, Uint8List(0));
      }

      // Generate heatmap tile image
      final tileImage = await _generateHeatmapTile(aqiData, bounds);

      return gmaps.Tile(256, 256, tileImage);
    } catch (e) {
      print('Error generating AQI tile: $e');
      // Return transparent tile on error
      return gmaps.Tile(256, 256, Uint8List(0));
    }
  }

  /// Calculate the geographic bounds of a tile
  gmaps.LatLngBounds _tileBounds(int x, int y, int zoom) {
    final n = (1 << zoom).toDouble();
    final lon1 = x / n * 360.0 - 180.0;
    final lat1 = (math.atan(_sinh(math.pi * (1 - 2 * y / n))) * 180.0 / math.pi);

    final lon2 = (x + 1) / n * 360.0 - 180.0;
    final lat2 = (math.atan(_sinh(math.pi * (1 - 2 * (y + 1) / n))) * 180.0 / math.pi);

    return gmaps.LatLngBounds(
      southwest: gmaps.LatLng(lat2, lon1),
      northeast: gmaps.LatLng(lat1, lon2),
    );
  }

  /// Get AQI data points for a tile
  Future<List<AQIDataPoint>> _getAQIDataForTile(gmaps.LatLngBounds bounds, int zoom) async {
    final List<AQIDataPoint> points = [];

    // Determine grid density based on zoom level
    final int gridSize = zoom >= 12 ? 8 : zoom >= 10 ? 6 : zoom >= 8 ? 4 : 2;

    final latStep = (bounds.northeast.latitude - bounds.southwest.latitude) / gridSize;
    final lonStep = (bounds.northeast.longitude - bounds.southwest.longitude) / gridSize;

    for (int i = 0; i <= gridSize; i++) {
      for (int j = 0; j <= gridSize; j++) {
        final lat = bounds.southwest.latitude + latStep * i;
        final lon = bounds.southwest.longitude + lonStep * j;

        final aqi = await getAQIAtLocation(lat, lon);
        if (aqi > 0) {
          points.add(AQIDataPoint(
            latitude: lat,
            longitude: lon,
            aqi: aqi,
          ));
        }
      }
    }

    return points;
  }

  /// Generate a heatmap tile image from AQI data
  Future<Uint8List> _generateHeatmapTile(List<AQIDataPoint> points, gmaps.LatLngBounds bounds) async {
    const int tileSize = 256;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    if (points.isEmpty) {
      final picture = recorder.endRecording();
      final img = await picture.toImage(tileSize, tileSize);
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      return byteData!.buffer.asUint8List();
    }

    // Create a continuous heatmap surface by interpolating colors across the entire tile
    final pixelData = List<int>.filled(tileSize * tileSize * 4, 0); // RGBA data

    // Convert data points to pixel coordinates
    final pixelPoints = points.map((point) {
      final x = ((point.longitude - bounds.southwest.longitude) /
                (bounds.northeast.longitude - bounds.southwest.longitude)) * tileSize;
      final y = ((bounds.northeast.latitude - point.latitude) /
                (bounds.northeast.latitude - bounds.southwest.latitude)) * tileSize;
      return _PixelPoint(x, y, point.aqi);
    }).toList();

    // Generate smooth interpolated surface with seamless blending
    for (int py = 0; py < tileSize; py++) {
      for (int px = 0; px < tileSize; px++) {
        final interpolatedAqi = math.max(1.0, _interpolateAQISmooth(px.toDouble(), py.toDouble(), pixelPoints, tileSize));
        final color = _getAQIColor(interpolatedAqi.toInt());
        final index = (py * tileSize + px) * 4;
        pixelData[index] = color.red;     // R
        pixelData[index + 1] = color.green; // G
        pixelData[index + 2] = color.blue;  // B
        pixelData[index + 3] = 153; // A (60% opacity for transparency)
      }
    }

    // Create image from pixel data
    final pixels = Uint8List.fromList(pixelData);
    final image = await _createImageFromPixels(pixels, tileSize, tileSize);

    // Draw the image on canvas
    canvas.drawImage(image, Offset.zero, Paint());

    final picture = recorder.endRecording();
    final img = await picture.toImage(tileSize, tileSize);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Get color for AQI value using industry-standard ranges
  Color _getAQIColor(int aqi) {
    if (aqi <= 25) return aqiColors[0]!;      // Good - Green
    if (aqi <= 75) return aqiColors[25]!;     // Fair - Yellow
    if (aqi <= 125) return aqiColors[75]!;   // Moderate - Orange
    if (aqi <= 175) return aqiColors[125]!;  // Poor - Red
    if (aqi <= 250) return aqiColors[175]!;  // Very Poor - Purple
    return aqiColors[250]!;                  // Hazardous - Maroon
  }

  /// Get AQI at a specific location (with caching)
  Future<int> getAQIAtLocation(double lat, double lon) async {
    final String cacheKey = '${(lat * 10).round() / 10.0}-${(lon * 10).round() / 10.0}';
    if (aqiCache.containsKey(cacheKey)) return aqiCache[cacheKey]!;

    // Use OpenWeatherMap API
    final String openWeatherApiKey = 'e305a2a09e3309305b986b90db6cd155';
    try {
      final url = Uri.parse('https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$openWeatherApiKey');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['list'] != null && data['list'].isNotEmpty) {
          final main = data['list'][0]['main'];
          final int aqi = main['aqi'];
          final int mappedAqi = _mapOpenWeatherAqiToStandard(aqi);
          aqiCache[cacheKey] = mappedAqi;
          return mappedAqi;
        }
      }
    } catch (e) {
      print('Error getting AQI: $e');
    }

    aqiCache[cacheKey] = 0;
    return 0;
  }

  /// Map OpenWeather AQI (1-5) to standard AQI ranges
  int _mapOpenWeatherAqiToStandard(int openWeatherAqi) {
    switch (openWeatherAqi) {
      case 1: return 25;   // Good
      case 2: return 75;   // Fair
      case 3: return 125;  // Moderate
      case 4: return 175;  // Poor
      case 5: return 250;  // Very Poor
      default: return 0;
    }
  }

  /// Interpolate AQI value at a pixel position using inverse distance weighting
  double _interpolateAQI(double px, double py, List<_PixelPoint> points, int tileSize) {
    if (points.isEmpty) return 0.0;

    double totalWeight = 0.0;
    double weightedSum = 0.0;

    for (final point in points) {
      final distance = math.sqrt(math.pow(px - point.x, 2) + math.pow(py - point.y, 2));
      if (distance < 1.0) {
        // Very close point, use its value directly
        return point.aqi.toDouble();
      }

      // Use inverse distance weighting with power of 2
      final weight = 1.0 / (distance * distance);
      totalWeight += weight;
      weightedSum += point.aqi * weight;
    }

    return totalWeight > 0 ? weightedSum / totalWeight : 0.0;
  }

  /// Smooth AQI interpolation with enhanced blending for seamless appearance
  double _interpolateAQISmooth(double px, double py, List<_PixelPoint> points, int tileSize) {
    if (points.isEmpty) return 0.0;

    // Use a larger influence radius for smoother, more natural blending
    const double maxInfluenceRadius = 100.0; // Increased for seamless transitions
    double totalWeight = 0.0;
    double weightedSum = 0.0;

    for (final point in points) {
      final distance = math.sqrt(math.pow(px - point.x, 2) + math.pow(py - point.y, 2));

      if (distance < 1.0) {
        // Very close point dominates for precision
        return point.aqi.toDouble();
      }

      if (distance <= maxInfluenceRadius) {
        // Use Gaussian-like weighting for ultra-smooth falloff
        final weight = math.exp(-distance * distance / (2 * maxInfluenceRadius * maxInfluenceRadius / 12));
        totalWeight += weight;
        weightedSum += point.aqi * weight;
      }
    }

    return totalWeight > 0 ? weightedSum / totalWeight : 0.0;
  }

  /// Calculate seamless blending factor to eliminate tile boundaries and jigsaw patterns
  double _calculateSeamlessBlend(int px, int py, int tileSize) {
    // Create a smooth falloff near tile edges to prevent hard boundaries and independent shapes
    const double edgeWidth = 25.0; // pixels from edge to start blending

    // Calculate distance from nearest edge
    final distFromLeft = px.toDouble();
    final distFromRight = (tileSize - 1 - px).toDouble();
    final distFromTop = py.toDouble();
    final distFromBottom = (tileSize - 1 - py).toDouble();

    final minDistFromEdge = math.min(math.min(distFromLeft, distFromRight),
                                   math.min(distFromTop, distFromBottom));

    if (minDistFromEdge >= edgeWidth) {
      return 1.0; // Full opacity in center for continuous surface
    } else {
      // Smooth falloff using cosine function for natural, seamless blending
      final t = minDistFromEdge / edgeWidth;
      return 0.2 + 0.8 * (1 - math.cos(t * math.pi / 2)); // Minimum 20% opacity at edges
    }
  }

  /// Create an image from raw pixel data
  Future<ui.Image> _createImageFromPixels(Uint8List pixels, int width, int height) async {
    final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
    final ui.ImageDescriptor descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final ui.Codec codec = await descriptor.instantiateCodec();
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }
}

/// Pixel coordinate point with AQI value
class _PixelPoint {
  final double x;
  final double y;
  final int aqi;

  _PixelPoint(this.x, this.y, this.aqi);
}

/// Data point for AQI visualization
class AQIDataPoint {
  final double latitude;
  final double longitude;
  final int aqi;

  AQIDataPoint({
    required this.latitude,
    required this.longitude,
    required this.aqi,
  });
}
