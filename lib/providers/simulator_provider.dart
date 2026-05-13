import 'dart:async';
import 'package:flutter/material.dart';
import '../models/device_status.dart';
import '../services/simulator_service.dart';
import 'sensor_provider.dart';
import 'actuator_provider.dart';

class SimulatorProvider extends ChangeNotifier {
  final SimulatorService _simulatorService = SimulatorService();

  bool _isActive = false;
  bool _simulateOffline = false;

  StreamSubscription? _dataSubscription;

  bool get isActive => _isActive;
  bool get simulateOffline => _simulateOffline;

  /// Toggle simulator mode on/off.
  void toggleSimulator(
    SensorProvider sensorProvider,
    ActuatorProvider actuatorProvider,
  ) {
    if (_isActive) {
      stopSimulator(actuatorProvider);
    } else {
      startSimulator(sensorProvider, actuatorProvider);
    }
  }

  /// Start the simulator: generate random data, set device online.
  void startSimulator(
    SensorProvider sensorProvider,
    ActuatorProvider actuatorProvider,
  ) {
    _isActive = true;
    _simulateOffline = false;

    // Set device online
    actuatorProvider.setDeviceStatus(DeviceStatus.online);

    // Listen to simulator data stream
    _dataSubscription = _simulatorService.dataStream.listen((data) {
      sensorProvider.updateSensorData(data);
    });

    _simulatorService.start();
    notifyListeners();
  }

  /// Stop the simulator.
  void stopSimulator(ActuatorProvider actuatorProvider) {
    _isActive = false;
    _simulateOffline = false;
    _simulatorService.stop();
    _dataSubscription?.cancel();
    _dataSubscription = null;

    actuatorProvider.setDeviceStatus(DeviceStatus.offline);
    notifyListeners();
  }

  /// Toggle simulate-offline mode (for testing hardware protection).
  void toggleSimulateOffline(ActuatorProvider actuatorProvider) {
    _simulateOffline = !_simulateOffline;

    if (_simulateOffline) {
      actuatorProvider.setDeviceStatus(DeviceStatus.offline);
    } else {
      actuatorProvider.setDeviceStatus(DeviceStatus.online);
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _dataSubscription?.cancel();
    _simulatorService.dispose();
    super.dispose();
  }
}
