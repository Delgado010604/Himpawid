import 'dart:convert';
import 'package:flutter/material.dart';
import '/flutter_flow/flutter_flow_util.dart';

Future<Map<String, dynamic>?> generateNotification() async {
  // Get current AQI data from app state
  final aqiValue = FFAppState().aqiValue;
  final aqiCategory = FFAppState().aqiCategory;
  final healthRisk = FFAppState().healthRisk;
  final locationName = FFAppState().currentLocation;

  // Skip if no AQI data available or AQI is Good (no notification needed)
  if (aqiValue == 0 || aqiCategory.isEmpty || aqiValue <= 50) {
    return null;
  }

  // Determine AQI label and comment based on AQI value
  String aqiLabel;
  String comment;
  if (aqiValue <= 100) {
    aqiLabel = 'Moderate';
    comment = 'Air quality is acceptable for most people';
  } else if (aqiValue <= 150) {
    aqiLabel = 'Unhealthy for Sensitive Groups';
    comment = 'People with health conditions should limit strenuous activities';
  } else if (aqiValue <= 200) {
    aqiLabel = 'Unhealthy';
    comment = 'Limit outdoor activities';
  } else if (aqiValue <= 300) {
    aqiLabel = 'Very Unhealthy';
    comment = 'Avoid going outside if possible';
  } else {
    aqiLabel = 'Hazardous';
    comment = 'Stay indoors, air is dangerous';
  }

  // Create notification data with new structure
  final notificationData = {
    'title': 'Himpawid System',
    'aqiLevel': aqiValue,
    'aqiLabel': aqiLabel,
    'comment': comment,
    'locationName': locationName.isNotEmpty ? locationName : 'Current Location',
    'timestamp': DateTime.now(),
  };

  return notificationData;
}
