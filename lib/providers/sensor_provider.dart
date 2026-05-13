import 'dart:async';
import 'package:flutter/material.dart';
import '../models/sensor_data.dart';
import '../utils/constants.dart';

class SensorProvider extends ChangeNotifier {
  SensorData _currentData = SensorData.empty();
  final List<SensorData> _history = [];

  SensorData get currentData => _currentData;
  List<SensorData> get history => List.unmodifiable(_history);

  // Individual sensor histories for separate charts
  List<double> get tempHistory => _history.map((d) => d.temperature).toList();
  List<double> get humidityHistory => _history.map((d) => d.humidity).toList();
  List<double> get soilHistory => _history.map((d) => d.soilMoisture).toList();
  List<double> get ldrHistory =>
      _history.map((d) => d.lightIntensity).toList();
  List<DateTime> get timestamps =>
      _history.map((d) => d.timestamp).toList();

  /// Update with new sensor data from MQTT or simulator.
  void updateSensorData(SensorData data) {
    _currentData = data;

    _history.add(data);

    // Keep only the last N data points
    if (_history.length > ChartConfig.maxDataPoints) {
      _history.removeAt(0);
    }

    notifyListeners();
  }

  /// Update from raw JSON map (from MQTT).
  void updateFromJson(Map<String, dynamic> json) {
    final data = SensorData.fromJson(json);
    updateSensorData(data);
  }

  /// Clear all history (e.g. on disconnect).
  void clearHistory() {
    _history.clear();
    _currentData = SensorData.empty();
    notifyListeners();
  }
}
