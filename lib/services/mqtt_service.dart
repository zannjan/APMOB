import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../utils/constants.dart';

/// Service class handling all MQTT communication.
/// Exposes streams for sensor data, device status, and connection state.
class MqttService {
  MqttServerClient? _client;
  String _host = MqttConfig.defaultHost;
  int _port = MqttConfig.defaultPort;

  // Stream controllers
  final StreamController<Map<String, dynamic>> _sensorDataController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<String> _deviceStatusController =
      StreamController<String>.broadcast();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();

  Stream<Map<String, dynamic>> get sensorDataStream =>
      _sensorDataController.stream;
  Stream<String> get deviceStatusStream => _deviceStatusController.stream;
  Stream<bool> get connectionStateStream => _connectionStateController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;

  void updateConfig({String? host, int? port}) {
    _host = host ?? _host;
    _port = port ?? _port;
  }

  Future<bool> connect() async {
    final clientId =
        '${MqttConfig.clientIdPrefix}${DateTime.now().millisecondsSinceEpoch}';

    _client = MqttServerClient(_host, clientId)
      ..port = _port
      ..keepAlivePeriod = MqttConfig.keepAlive
      ..autoReconnect = false
      ..logging(on: false)
      ..onDisconnected = _onDisconnected
      ..onConnected = _onConnected
      ..onSubscribed = _onSubscribed;

    // Set Last Will & Testament
    final connMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    _client!.connectionMessage = connMessage;

    try {
      debugPrint('[MQTT] Connecting to $_host:$_port...');
      await _client!.connect();
    } catch (e) {
      debugPrint('[MQTT] Connection failed: $e');
      _client?.disconnect();
      _isConnected = false;
      _connectionStateController.add(false);
      _scheduleReconnect();
      return false;
    }

    if (_client?.connectionStatus?.state == MqttConnectionState.connected) {
      debugPrint('[MQTT] Connected successfully');
      _isConnected = true;
      _reconnectAttempts = 0;
      _connectionStateController.add(true);
      _subscribeToTopics();
      _listenToMessages();
      return true;
    } else {
      debugPrint(
          '[MQTT] Connection failed - status: ${_client?.connectionStatus}');
      _isConnected = false;
      _connectionStateController.add(false);
      _scheduleReconnect();
      return false;
    }
  }

  void _subscribeToTopics() {
    _client?.subscribe(MqttConfig.topicSensorData, MqttQos.atLeastOnce);
    _client?.subscribe(MqttConfig.topicDeviceStatus, MqttQos.atLeastOnce);
  }

  void _listenToMessages() {
    _client?.updates?.listen((List<MqttReceivedMessage<MqttMessage>> messages) {
      for (final message in messages) {
        final topic = message.topic;
        final payload = message.payload as MqttPublishMessage;
        final payloadString = MqttPublishPayload.bytesToStringAsString(
            payload.payload.message);

        debugPrint('[MQTT] Received on $topic: $payloadString');

        if (topic == MqttConfig.topicSensorData) {
          try {
            final data = jsonDecode(payloadString) as Map<String, dynamic>;
            _sensorDataController.add(data);
          } catch (e) {
            debugPrint('[MQTT] Failed to parse sensor data: $e');
          }
        } else if (topic == MqttConfig.topicDeviceStatus) {
          _deviceStatusController.add(payloadString.trim().toLowerCase());
        }
      }
    });
  }

  void publishControl(Map<String, dynamic> controlData) {
    if (!_isConnected || _client == null) {
      debugPrint('[MQTT] Cannot publish - not connected');
      return;
    }

    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(controlData));

    _client!.publishMessage(
      MqttConfig.topicControlDevices,
      MqttQos.atLeastOnce,
      builder.payload!,
    );

    debugPrint('[MQTT] Published to ${MqttConfig.topicControlDevices}: $controlData');
  }

  void _onConnected() {
    debugPrint('[MQTT] Connected callback fired');
    _isConnected = true;
    _connectionStateController.add(true);
  }

  void _onDisconnected() {
    debugPrint('[MQTT] Disconnected');
    _isConnected = false;
    _connectionStateController.add(false);
    _scheduleReconnect();
  }

  void _onSubscribed(String topic) {
    debugPrint('[MQTT] Subscribed to: $topic');
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('[MQTT] Max reconnect attempts reached');
      return;
    }

    _reconnectTimer?.cancel();
    final delay = Duration(seconds: (2 << _reconnectAttempts).clamp(1, 60));
    _reconnectAttempts++;

    debugPrint(
        '[MQTT] Scheduling reconnect attempt $_reconnectAttempts in ${delay.inSeconds}s');

    _reconnectTimer = Timer(delay, () async {
      await connect();
    });
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;
    _client?.disconnect();
    _isConnected = false;
    _connectionStateController.add(false);
    debugPrint('[MQTT] Disconnected by user');
  }

  void dispose() {
    _reconnectTimer?.cancel();
    disconnect();
    _sensorDataController.close();
    _deviceStatusController.close();
    _connectionStateController.close();
  }
}
