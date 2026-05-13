import 'dart:async';
import 'package:flutter/material.dart';
import '../models/device_status.dart';
import '../services/mqtt_service.dart';
import '../utils/constants.dart';
import 'sensor_provider.dart';
import 'actuator_provider.dart';

class MqttProvider extends ChangeNotifier {
  final MqttService _mqttService = MqttService();

  bool _isConnected = false;
  bool _isConnecting = false;
  String _host = MqttConfig.defaultHost;
  int _port = MqttConfig.defaultPort;

  StreamSubscription? _sensorSub;
  StreamSubscription? _statusSub;
  StreamSubscription? _connectionSub;

  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  String get host => _host;
  int get port => _port;

  /// Connect to the MQTT broker and wire up data streams.
  Future<void> connect(
    SensorProvider sensorProvider,
    ActuatorProvider actuatorProvider,
  ) async {
    _isConnecting = true;
    notifyListeners();

    _mqttService.updateConfig(host: _host, port: _port);

    // Listen for connection state changes
    _connectionSub = _mqttService.connectionStateStream.listen((connected) {
      _isConnected = connected;
      _isConnecting = false;
      if (!connected) {
        actuatorProvider.setDeviceStatus(DeviceStatus.offline);
      }
      notifyListeners();
    });

    // Listen for sensor data
    _sensorSub = _mqttService.sensorDataStream.listen((json) {
      sensorProvider.updateFromJson(json);
    });

    // Listen for device status
    _statusSub = _mqttService.deviceStatusStream.listen((statusStr) {
      actuatorProvider.setDeviceStatusFromString(statusStr);
    });

    await _mqttService.connect();

    _isConnecting = false;
    notifyListeners();
  }

  /// Disconnect from broker.
  void disconnect(ActuatorProvider actuatorProvider) {
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _connectionSub?.cancel();
    _mqttService.disconnect();
    _isConnected = false;
    _isConnecting = false;
    actuatorProvider.setDeviceStatus(DeviceStatus.offline);
    notifyListeners();
  }

  /// Publish actuator control state.
  void publishControl(ActuatorProvider actuatorProvider) {
    _mqttService.publishControl(actuatorProvider.toControlPayload());
  }

  /// Update broker configuration.
  void updateConfig(String host, int port) {
    _host = host;
    _port = port;
    notifyListeners();
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _connectionSub?.cancel();
    _mqttService.dispose();
    super.dispose();
  }
}
