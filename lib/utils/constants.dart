import 'package:flutter/material.dart';

// ──────────────────────────────────────────────
// COLOR PALETTE
// ──────────────────────────────────────────────
class AppColors {
  static const Color primary = Color(0xFF2E7D32);       // Hijau Forest
  static const Color primaryLight = Color(0xFF60AD5E);
  static const Color primaryDark = Color(0xFF005005);

  static const Color secondary = Color(0xFF2196F3);      // Biru
  static const Color secondaryLight = Color(0xFF6EC6FF);
  static const Color secondaryDark = Color(0xFF0069C0);

  static const Color background = Color(0xFFFFFFFF);     // Putih bersih
  static const Color surface = Color(0xFFF5F5F5);        // Abu-abu sangat muda
  static const Color error = Color(0xFFD32F2F);          // Merah

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // Sensor card accent colors
  static const Color tempColor = Color(0xFFFF9800);      // Orange — Suhu
  static const Color humidityColor = Color(0xFF2196F3);  // Blue — Kelembaban Udara
  static const Color soilColor = Color(0xFF4CAF50);      // Green — Kelembaban Tanah
  static const Color ldrColor = Color(0xFFFFC107);       // Amber — Intensitas Cahaya

  // Status
  static const Color online = Color(0xFF2E7D32);
  static const Color offline = Color(0xFFD32F2F);

  // Simulator banner
  static const Color simulatorBanner = Color(0xFFFFF3E0);
  static const Color simulatorBannerText = Color(0xFFE65100);
}

// ──────────────────────────────────────────────
// MQTT CONFIGURATION
// ──────────────────────────────────────────────
class MqttConfig {
  static const String defaultHost = 'broker.emqx.io';
  static const int defaultPort = 1883;
  static const String clientIdPrefix = 'smartgrow_flutter_';
  static const int keepAlive = 30;

  // Topics
  static const String topicSensorData = 'my_iot_app/sensors/data';
  static const String topicDeviceStatus = 'my_iot_app/status';
  static const String topicControlDevices = 'my_iot_app/control/devices';
}

// ──────────────────────────────────────────────
// MOCK AUTH CREDENTIALS
// ──────────────────────────────────────────────
class MockCredentials {
  static const String email = 'admin@smartgrow.io';
  static const String password = 'admin123';
  static const String displayName = 'SmartGrow Admin';
}

// ──────────────────────────────────────────────
// SENSOR DATA RANGES (for simulator)
// ──────────────────────────────────────────────
class SensorRanges {
  static const double tempMin = 20.0;
  static const double tempMax = 40.0;
  static const double humidityMin = 40.0;
  static const double humidityMax = 90.0;
  static const double soilMin = 10.0;
  static const double soilMax = 80.0;
  static const double ldrMin = 100.0;
  static const double ldrMax = 1000.0;
}

// ──────────────────────────────────────────────
// UI STRINGS
// ──────────────────────────────────────────────
class AppStrings {
  static const String appName = 'SmartGrow IoT';
  static const String tagline = 'Smart Plant Monitoring';

  // Auth
  static const String login = 'Login';
  static const String signUp = 'Sign Up';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Konfirmasi Password';
  static const String fullName = 'Nama Lengkap';
  static const String loginSubtitle = 'Masuk ke akun SmartGrow Anda';
  static const String signUpSubtitle = 'Buat akun baru untuk memulai';
  static const String noAccount = 'Belum punya akun? ';
  static const String hasAccount = 'Sudah punya akun? ';

  // Dashboard
  static const String dashboard = 'Dashboard';
  static const String deviceStatus = 'Status Perangkat';
  static const String onlineStatus = 'Online';
  static const String offlineStatus = 'Offline';
  static const String sensorMonitoring = 'Monitoring Sensor';
  static const String historicalData = 'Data Historis';
  static const String actuatorControl = 'Kontrol Aktuator';

  // Sensors
  static const String temperature = 'Suhu';
  static const String humidity = 'Kelembaban Udara';
  static const String soilMoisture = 'Kelembaban Tanah';
  static const String lightIntensity = 'Intensitas Cahaya';

  // Actuators
  static const String waterPump = 'Pompa Air';
  static const String lamp = 'Lampu';
  static const String humidifier = 'Air Humidifier';

  // Settings
  static const String settings = 'Pengaturan';
  static const String mqttSettings = 'Konfigurasi MQTT';
  static const String brokerHost = 'Broker Host';
  static const String brokerPort = 'Port';
  static const String simulatorMode = 'Mode Simulator';
  static const String simulatorDesc = 'Generate data sensor acak untuk testing';
  static const String simulateOffline = 'Simulasi Offline';
  static const String simulateOfflineDesc = 'Simulasikan perangkat dalam status offline';

  // Messages
  static const String offlineWarning = '⚠️ Perangkat sedang offline. Kontrol tidak tersedia.';
  static const String simulatorActive = '🔧 Simulator Mode Aktif';
  static const String loginSuccess = 'Login berhasil!';
  static const String loginFailed = 'Email atau password salah.';
  static const String signUpSuccess = 'Akun berhasil dibuat! Silakan login.';
  static const String logoutConfirm = 'Apakah Anda yakin ingin logout?';
}

// ──────────────────────────────────────────────
// MAX DATA POINTS FOR CHART
// ──────────────────────────────────────────────
class ChartConfig {
  static const int maxDataPoints = 60;
}
