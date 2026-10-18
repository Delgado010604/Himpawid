import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'heatmap_widget.dart' show HeatmapWidget;
import 'aqi_tile_provider.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

class HeatmapModel extends FlutterFlowModel<HeatmapWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter;
  late Completer<GoogleMapController> googleMapsController;
  double? googleMapsZoom;

  // State field(s) for tile overlays.
  Set<gmaps.TileOverlay> tileOverlays = {};

  // State field(s) for heatmaps.
  Set<gmaps.Heatmap> heatmaps = {};

  // AQI tile provider for smooth heatmap rendering
  AQITileProvider? aqiTileProvider;

  // State field(s) for markers.
  Set<gmaps.Marker> markers = {};

  // Custom marker icons for different AQI levels
  late BitmapDescriptor goodMarkerIcon;
  late BitmapDescriptor fairMarkerIcon;
  late BitmapDescriptor moderateMarkerIcon;
  late BitmapDescriptor poorMarkerIcon;
  late BitmapDescriptor veryPoorMarkerIcon;
  late BitmapDescriptor hazardousMarkerIcon;
  late BitmapDescriptor userLocationIcon;

  // Current time for clock
  DateTime currentTime = DateTime.now();

  // Current AQI for background color
  int currentAQI = 0;

  // AQI cache for tile provider
  static Map<String, int> aqiCache = {};

  // AQI category colors from API
  static Map<String, Color> categoryColors = {
    'Good': const Color(0xFF00E400),
    'Fair': const Color(0xFFFFFF00),
    'Moderate': const Color(0xFFFF7E00),
    'Poor': const Color(0xFFFF0000),
    'Very Poor': const Color(0xFF8F3F97),
    'Hazardous': const Color(0xFF7E0023),
  };

  @override
  void initState(BuildContext context) {
    googleMapsController = Completer<GoogleMapController>();
    _initializeMarkerIcons();
  }

  Future<void> _initializeMarkerIcons() async {
    goodMarkerIcon = await _createCustomMarkerIcon(Colors.green.shade700, '25');
    fairMarkerIcon = await _createCustomMarkerIcon(Colors.yellow.shade700, '75');
    moderateMarkerIcon = await _createCustomMarkerIcon(Colors.orange.shade700, '125');
    poorMarkerIcon = await _createCustomMarkerIcon(Colors.red.shade700, '175');
    veryPoorMarkerIcon = await _createCustomMarkerIcon(Colors.purple.shade700, '250');
    hazardousMarkerIcon = await _createCustomMarkerIcon(Colors.brown.shade700, '300+');
    userLocationIcon = await _createCustomMarkerIcon(Colors.blue.shade700, 'YOU');
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon(Color color, String label) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = color;

    if (label == 'YOU') {
      final Path path = Path();
      path.moveTo(25, 5);
      path.lineTo(15, 45);
      path.lineTo(35, 45);
      path.close();
      canvas.drawPath(path, paint);

      final Paint borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawPath(path, borderPaint);
    } else {
      canvas.drawCircle(Offset(25, 25), 20, paint);

      final Paint borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset(25, 25), 20, borderPaint);
    }

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(25 - textPainter.width / 2, 25 - textPainter.height / 2));

    final ui.Picture picture = pictureRecorder.endRecording();
    final ui.Image image = await picture.toImage(50, 50);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  @override
  void dispose() {
    if (googleMapsController.isCompleted) {
      googleMapsController.future.then((controller) => controller.dispose());
    }
  }

  Future<List<gmaps.WeightedLatLng>> _fetchAQIWeightedPoints(
    gmaps.LatLngBounds bounds,
    double zoom,
  ) async {
    final List<gmaps.WeightedLatLng> points = [];

    final int grid = zoom >= 13
        ? 30
        : zoom >= 10
            ? 25
            : zoom >= 7
                ? 20
                : 15;

    final latStep = (bounds.northeast.latitude - bounds.southwest.latitude) / grid;
    final lonStep = (bounds.northeast.longitude - bounds.southwest.longitude) / grid;

    for (int i = 0; i <= grid; i++) {
      for (int j = 0; j <= grid; j++) {
        final lat = bounds.southwest.latitude + latStep * i;
        final lon = bounds.southwest.longitude + lonStep * j;

        final aqi = await getAQIAtLocation(lat, lon);
        if (aqi <= 0) continue;

        points.add(
          gmaps.WeightedLatLng(
            gmaps.LatLng(lat, lon),
            weight: aqi.toDouble(),
          ),
        );
      }
    }
    return points;
  }

  Future<void> updateHeatmapData(gmaps.LatLngBounds bounds, double zoom) async {
    final Set<gmaps.Marker> newMarkers = {};
    final Set<gmaps.TileOverlay> newTileOverlays = {};

    final double baseLat = FFAppState().latitude;
    final double baseLon = FFAppState().longitude;

    final aqi = await getAQIAtLocation(baseLat, baseLon);

    newMarkers.add(
      gmaps.Marker(
        markerId: gmaps.MarkerId('user_location'),
        position: gmaps.LatLng(baseLat, baseLon),
        icon: userLocationIcon,
        infoWindow: gmaps.InfoWindow(
          title: 'Your Location',
          snippet: 'AQI: $aqi - ${_getAQIStatus(aqi)}',
        ),
      ),
    );

    markers = newMarkers;
    currentAQI = aqi;

    // Initialize AQI tile provider if not already done
    if (aqiTileProvider == null) {
      aqiTileProvider = AQITileProvider();
    }

    // Create tile overlay for AQI heatmap
    newTileOverlays.add(
      gmaps.TileOverlay(
        tileOverlayId: const gmaps.TileOverlayId('aqi_heatmap'),
        tileProvider: aqiTileProvider!,
        zIndex: 1,
      ),
    );

    tileOverlays = newTileOverlays;
    print('Tile overlay updated for AQI heatmap');
  }

  String _getAQIStatus(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Fair';
    if (aqi <= 150) return 'Moderate';
    if (aqi <= 200) return 'Poor';
    if (aqi <= 300) return 'Very Poor';
    return 'Hazardous';
  }

  int _mapOpenWeatherAqiToStandard(int openWeatherAqi) {
    // OpenWeather AQI: 1=Good, 2=Fair, 3=Moderate, 4=Poor, 5=Very Poor
    // Map to standard AQI ranges
    switch (openWeatherAqi) {
      case 1: return 25;   // Good
      case 2: return 75;   // Fair
      case 3: return 125;  // Moderate
      case 4: return 175;  // Poor
      case 5: return 250;  // Very Poor
      default: return 0;
    }
  }

  Future<int> getAQIAtLocation(double lat, double lon) async {
    final String cacheKey = '${(lat * 10).round() / 10.0}-${(lon * 10).round() / 10.0}';
    if (aqiCache.containsKey(cacheKey)) return aqiCache[cacheKey]!;

    // Use a valid OpenWeather API key - replace with your actual key
    final String openWeatherApiKey = 'e305a2a09e3309305b986b90db6cd155'; // Replace with your OpenWeather API key
    try {
      final url = Uri.parse('https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$openWeatherApiKey');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['list'] != null && data['list'].isNotEmpty) {
          final main = data['list'][0]['main'];
          final int aqi = main['aqi'];
          // Map OpenWeather AQI (1-5) to standard AQI ranges
          final int mappedAqi = _mapOpenWeatherAqiToStandard(aqi);
          aqiCache[cacheKey] = mappedAqi;
          return mappedAqi;
        }
      } else {
        print('OpenWeather API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error getting AQI from OpenWeather: $e');
    }
    aqiCache[cacheKey] = 0;
    return 0;
  }

  static Color getAQIColorStatic(int aqi) {
    if (aqi <= 50) return const Color(0xFF00E400);
    if (aqi <= 100) return const Color(0xFFFFFF00);
    if (aqi <= 150) return const Color(0xFFFF7E00);
    if (aqi <= 200) return const Color(0xFFFF0000);
    if (aqi <= 300) return const Color(0xFF8F3F97);
    return const Color(0xFF7E0023);
  }

  double _calculateHeatmapWeight(int aqi) => aqi.clamp(0, 500).toDouble();

  String generateAQIStyle(int aqi) {
    Map<String, String> colorScheme;
    if (aqi <= 50) {
      colorScheme = {
        'geometry': '#E8F5E8',
        'water': '#81C784',
        'landscape': '#C8E6C9',
        'road': '#A5D6A7',
        'poi': '#66BB6A',
      };
    } else if (aqi <= 100) {
      colorScheme = {
        'geometry': '#FFF3E0',
        'water': '#FFB74D',
        'landscape': '#FFCC80',
        'road': '#FF9800',
        'poi': '#F57C00',
      };
    } else if (aqi <= 150) {
      colorScheme = {
        'geometry': '#FFFDE7',
        'water': '#FFF176',
        'landscape': '#FFF9C4',
        'road': '#FFEB3B',
        'poi': '#FBC02D',
      };
    } else if (aqi <= 200) {
      colorScheme = {
        'geometry': '#FFEBEE',
        'water': '#E57373',
        'landscape': '#EF5350',
        'road': '#F44336',
        'poi': '#D32F2F',
      };
    } else if (aqi <= 300) {
      colorScheme = {
        'geometry': '#F3E5F5',
        'water': '#BA68C8',
        'landscape': '#CE93D8',
        'road': '#9C27B0',
        'poi': '#7B1FA2',
      };
    } else {
      colorScheme = {
        'geometry': '#FCE4EC',
        'water': '#AD1457',
        'landscape': '#E91E63',
        'road': '#C2185B',
        'poi': '#880E4F',
      };
    }

    return '''[
      {
        "elementType": "geometry",
        "stylers": [{"color": "${colorScheme['geometry']}"}]
      },
      {
        "featureType": "water",
        "elementType": "geometry",
        "stylers": [{"color": "${colorScheme['water']}"}]
      },
      {
        "featureType": "landscape",
        "elementType": "geometry",
        "stylers": [{"color": "${colorScheme['landscape']}"}]
      },
      {
        "featureType": "road",
        "elementType": "geometry",
        "stylers": [{"color": "${colorScheme['road']}"}]
      },
      {
        "featureType": "poi",
        "elementType": "geometry",
        "stylers": [{"color": "${colorScheme['poi']}"}]
      },
      {
        "elementType": "labels",
        "stylers": [{"visibility": "off"}]
      }
    ]''';
  }
}
