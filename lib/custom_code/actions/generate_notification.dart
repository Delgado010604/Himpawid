import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '/flutter_flow/flutter_flow_util.dart';

Future<void> generateNotification() async {
  final firestore = FirebaseFirestore.instance;

  // Get current AQI data from app state
  final aqiValue = FFAppState().aqiValue;
  final aqiCategory = FFAppState().aqiCategory;
  final healthRisk = FFAppState().healthRisk;
  final locationName = FFAppState().currentLocation;

  // Skip if no AQI data available
  if (aqiValue == 0 || aqiCategory.isEmpty) {
    return;
  }

  // Determine AQI label and comment based on AQI value
  String aqiLabel;
  String comment;
  if (aqiValue <= 50) {
    aqiLabel = 'Good';
    comment = 'Air quality is good, safe to be outdoors';
  } else if (aqiValue <= 100) {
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
    'timestamp': FieldValue.serverTimestamp(),
  };

  try {
    // Save to Firestore
    await firestore.collection('notifications').add(notificationData);
  } catch (e) {
    // Handle error silently for now
    print('Error saving notification: $e');
  }
}
