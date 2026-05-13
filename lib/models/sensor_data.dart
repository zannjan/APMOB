class SensorData {
  final double temperature;
  final double humidity;
  final double soilMoisture;
  final double lightIntensity;
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.lightIntensity,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: (json['temp'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['hum'] as num?)?.toDouble() ?? 0.0,
      soilMoisture: (json['soil'] as num?)?.toDouble() ?? 0.0,
      lightIntensity: (json['ldr'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temp': temperature,
      'hum': humidity,
      'soil': soilMoisture,
      'ldr': lightIntensity,
    };
  }

  factory SensorData.empty() {
    return SensorData(
      temperature: 0.0,
      humidity: 0.0,
      soilMoisture: 0.0,
      lightIntensity: 0.0,
    );
  }

  SensorData copyWith({
    double? temperature,
    double? humidity,
    double? soilMoisture,
    double? lightIntensity,
    DateTime? timestamp,
  }) {
    return SensorData(
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      lightIntensity: lightIntensity ?? this.lightIntensity,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
