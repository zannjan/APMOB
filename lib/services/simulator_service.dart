import 'dart:async';
import 'dart:math';
import '../models/sensor_data.dart';
import '../utils/constants.dart';

/// Generates random sensor data at regular intervals for testing
/// without physical hardware.
class SimulatorService {
  Timer? _timer;
  final Random _random = Random();
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  final StreamController<SensorData> _dataController =
      StreamController<SensorData>.broadcast();

  Stream<SensorData> get dataStream => _dataController.stream;

  // Smooth simulation: track last values for gradual changes
  double _lastTemp = 28.0;
  double _lastHum = 65.0;
  double _lastSoil = 45.0;
  double _lastLdr = 500.0;

  void start() {
    if (_isRunning) return;
    _isRunning = true;

    // Generate initial data immediately
    _generateData();

    // Then generate every 3-5 seconds randomly
    _scheduleNext();
  }

  void _scheduleNext() {
    if (!_isRunning) return;

    final intervalMs = 3000 + _random.nextInt(2001); // 3000-5000ms
    _timer = Timer(Duration(milliseconds: intervalMs), () {
      if (_isRunning) {
        _generateData();
        _scheduleNext();
      }
    });
  }

  void _generateData() {
    // Smooth random walk: small deviation from last value
    _lastTemp = _clamp(
      _lastTemp + (_random.nextDouble() - 0.5) * 3.0,
      SensorRanges.tempMin,
      SensorRanges.tempMax,
    );
    _lastHum = _clamp(
      _lastHum + (_random.nextDouble() - 0.5) * 5.0,
      SensorRanges.humidityMin,
      SensorRanges.humidityMax,
    );
    _lastSoil = _clamp(
      _lastSoil + (_random.nextDouble() - 0.5) * 4.0,
      SensorRanges.soilMin,
      SensorRanges.soilMax,
    );
    _lastLdr = _clamp(
      _lastLdr + (_random.nextDouble() - 0.5) * 80.0,
      SensorRanges.ldrMin,
      SensorRanges.ldrMax,
    );

    final data = SensorData(
      temperature: double.parse(_lastTemp.toStringAsFixed(1)),
      humidity: double.parse(_lastHum.toStringAsFixed(1)),
      soilMoisture: double.parse(_lastSoil.toStringAsFixed(1)),
      lightIntensity: double.parse(_lastLdr.toStringAsFixed(0)),
    );

    _dataController.add(data);
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max);
  }

  void stop() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _dataController.close();
  }
}
