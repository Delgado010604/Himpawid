// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'generate_notification.dart';

Future<void> getLocationAndAirQuality() async {
  // Get location first
  try {
    // Check if location service is enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      FFAppState().update(() {
        FFAppState().currentLocation = 'Location services disabled';
      });
      return;
    }

    // Check permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        FFAppState().update(() {
          FFAppState().currentLocation = 'Location permission denied';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      FFAppState().update(() {
        FFAppState().currentLocation = 'Location permission permanently denied';
      });
      return;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );

    // Update app state with coordinates
    FFAppState().update(() {
      FFAppState().latitude = position.latitude;
      FFAppState().longitude = position.longitude;
    });

    // Get city name using Google Geocoding API
    final String geocodingApiKey = 'AIzaSyDt6RQVJmjRWo7ZvrJ10je8pEoSZDgAOfU';
    final geocodingUrl = 'https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=$geocodingApiKey';

    try {
      final geocodingResponse = await http.get(Uri.parse(geocodingUrl));
      if (geocodingResponse.statusCode == 200) {
        final geocodingData = json.decode(geocodingResponse.body);
        if (geocodingData['results'] != null && geocodingData['results'].isNotEmpty) {
          String cityName = 'Unknown Location';
          for (var result in geocodingData['results']) {
            for (var component in result['address_components']) {
              if (component['types'].contains('locality')) {
                cityName = component['long_name'];
                break;
              }
            }
            if (cityName != 'Unknown Location') break;
          }
          FFAppState().update(() {
            FFAppState().currentLocation = cityName;
          });
        }
      }
    } catch (e) {
      FFAppState().update(() {
        FFAppState().currentLocation = 'Error getting location';
      });
    }
  } catch (e) {
    FFAppState().update(() {
      FFAppState().currentLocation = 'Error getting location';
    });
  }

  // Then get air quality data (only if we have coordinates)
  if (FFAppState().latitude != 0.0 && FFAppState().longitude != 0.0) {
    final String openWeatherApiKey = 'e305a2a09e3309305b986b90db6cd155';
    final double lat = FFAppState().latitude;
    final double lon = FFAppState().longitude;

    // Set loading state
    FFAppState().update(() {
      FFAppState().isLoadingAQI = true;
      FFAppState().aqiError = '';
    });

    try {
      final aqiUrl = 'https://api.openweathermap.org/data/2.5/air_pollution?lat=$lat&lon=$lon&appid=$openWeatherApiKey';
      final response = await http.get(Uri.parse(aqiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['list'] != null && data['list'].isNotEmpty) {
          final airQualityData = data['list'][0];
          final int apiAqi = airQualityData['main']['aqi']; // Get AQI from API (1-5 scale)

          // Map API AQI to EPA scale and labels
          final Map<String, dynamic> aqiMapping = _mapApiAqiToEpa(apiAqi);

          final int numericalAqi = aqiMapping['numericalAqi'];
          final String healthRisk = aqiMapping['healthRisk'];
          final Color gaugeColor = aqiMapping['gaugeColor'];

          // Calculate gauge progress: numericalAqi / 500
          int gaugeProgress = ((numericalAqi / 500) * 100).round();
          int remaining = 100 - gaugeProgress;

          // Update app state with air quality data
          FFAppState().update(() {
            FFAppState().aqiValue = numericalAqi;
            FFAppState().aqiCategory = 'AQI';
            FFAppState().healthRisk = healthRisk;
            FFAppState().percentages = [gaugeProgress, remaining];
            FFAppState().gaugeColor = gaugeColor;
            FFAppState().isLoadingAQI = false;
          });

          // Parse pollutants data from OpenWeatherMap API response
          final components = airQualityData['components'];
          final double pm25 = components['pm2_5']?.toDouble() ?? 0.0;
          final double pm10 = components['pm10']?.toDouble() ?? 0.0;
          final double co = components['co']?.toDouble() ?? 0.0;
          final double no = components['no']?.toDouble() ?? 0.0;
          final double no2 = components['no2']?.toDouble() ?? 0.0;
          final double o3 = components['o3']?.toDouble() ?? 0.0;
          final double so2 = components['so2']?.toDouble() ?? 0.0;
          final double nh3 = components['nh3']?.toDouble() ?? 0.0;

          Map<String, String> pollutantsMap = {};
          pollutantsMap['CO'] = co.toStringAsFixed(2);
          pollutantsMap['NO'] = no.toStringAsFixed(2);
          pollutantsMap['NO2'] = no2.toStringAsFixed(2);
          pollutantsMap['O3'] = o3.toStringAsFixed(2);
          pollutantsMap['SO2'] = so2.toStringAsFixed(2);
          pollutantsMap['PM2_5'] = pm25.toStringAsFixed(2);
          pollutantsMap['PM10'] = pm10.toStringAsFixed(2);
          pollutantsMap['NH3'] = nh3.toStringAsFixed(2);
          pollutantsMap['AQI'] = numericalAqi.toString();

          FFAppState().update(() {
            FFAppState().pollutants = pollutantsMap;
          });

          // Generate and save notification
          await generateNotification();
        } else {
          FFAppState().update(() {
            FFAppState().aqiError = 'No air quality data available';
            FFAppState().isLoadingAQI = false;
          });
        }
      } else {
        FFAppState().update(() {
          FFAppState().aqiError = 'Failed to fetch air quality data: ${response.statusCode}';
          FFAppState().isLoadingAQI = false;
        });
      }
    } catch (e) {
      FFAppState().update(() {
        FFAppState().aqiError = 'Error fetching air quality data: $e';
        FFAppState().isLoadingAQI = false;
      });
    }
  }

  // Update current date and time
  FFAppState().update(() {
    FFAppState().currentDateTime = DateFormat('MMMM d, y, h:mm a').format(DateTime.now());
  });
}

// Map API AQI (1-5) to EPA scale and labels
Map<String, dynamic> _mapApiAqiToEpa(int apiAqi) {
  switch (apiAqi) {
    case 1:
      return {
        'numericalAqi': 25,
        'healthRisk': 'Good',
        'gaugeColor': Color(0xFF00E400), // Green
      };
    case 2:
      return {
        'numericalAqi': 75,
        'healthRisk': 'Moderate',
        'gaugeColor': Color(0xFFFFFF00), // Yellow
      };
    case 3:
      return {
        'numericalAqi': 125,
        'healthRisk': 'Unhealthy for Sensitive Groups',
        'gaugeColor': Color(0xFFFF7E00), // Orange
      };
    case 4:
      return {
        'numericalAqi': 175,
        'healthRisk': 'Unhealthy',
        'gaugeColor': Color(0xFFFF0000), // Red
      };
    case 5:
      return {
        'numericalAqi': 225,
        'healthRisk': 'Very Unhealthy',
        'gaugeColor': Color(0xFF8F3F97), // Purple
      };
    default:
      return {
        'numericalAqi': 0,
        'healthRisk': 'Unknown',
        'gaugeColor': Color(0xFF1B998B), // Default green
      };
  }
}
