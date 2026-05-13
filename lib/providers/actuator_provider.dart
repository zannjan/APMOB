import 'package:flutter/material.dart';
import '../models/device_status.dart';

class ActuatorProvider extends ChangeNotifier {
  // Actuator states
  bool _pumpOn = false;
  bool _lampOn = false;
  bool _humidifierOn = false;

  // Device status (from MQTT or simulator)
  DeviceStatus _deviceStatus = DeviceStatus.offline;

  // Getters
  bool get pumpOn => _pumpOn;
  bool get lampOn => _lampOn;
  bool get humidifierOn => _humidifierOn;
  DeviceStatus get deviceStatus => _deviceStatus;

  bool get isDeviceOnline => _deviceStatus == DeviceStatus.online;

  /// Toggle an actuator. Returns false if device is offline (protected).
  bool togglePump() {
    if (!isDeviceOnline) return false;
    _pumpOn = !_pumpOn;
    notifyListeners();
    return true;
  }

  bool toggleLamp() {
    if (!isDeviceOnline) return false;
    _lampOn = !_lampOn;
    notifyListeners();
    return true;
  }

  bool toggleHumidifier() {
    if (!isDeviceOnline) return false;
    _humidifierOn = !_humidifierOn;
    notifyListeners();
    return true;
  }

  /// Update device status (from MQTT status topic or simulator).
  void setDeviceStatus(DeviceStatus status) {
    _deviceStatus = status;

    // If going offline, force all actuators off (safety)
    if (status == DeviceStatus.offline) {
      _pumpOn = false;
      _lampOn = false;
      _humidifierOn = false;
    }

    notifyListeners();
  }

  /// Parse status string from MQTT.
  void setDeviceStatusFromString(String statusStr) {
    switch (statusStr.trim().toLowerCase()) {
      case 'online':
        setDeviceStatus(DeviceStatus.online);
        break;
      case 'offline':
        setDeviceStatus(DeviceStatus.offline);
        break;
      default:
        setDeviceStatus(DeviceStatus.offline);
    }
  }

  /// Get current actuator states as a map (for MQTT publish).
  Map<String, dynamic> toControlPayload() {
    return {
      'pump': _pumpOn,
      'lamp': _lampOn,
      'humidifier': _humidifierOn,
    };
  }

  /// Reset all actuators.
  void resetAll() {
    _pumpOn = false;
    _lampOn = false;
    _humidifierOn = false;
    notifyListeners();
  }
}
