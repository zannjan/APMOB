import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mqtt_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/actuator_provider.dart';
import '../../providers/simulator_provider.dart';
import '../../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _hostCtrl;
  late TextEditingController _portCtrl;

  @override
  void initState() {
    super.initState();
    final mqtt = context.read<MqttProvider>();
    _hostCtrl = TextEditingController(text: mqtt.host);
    _portCtrl = TextEditingController(text: mqtt.port.toString());
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mqtt = context.watch<MqttProvider>();
    final simulator = context.watch<SimulatorProvider>();
    final sensor = context.read<SensorProvider>();
    final actuator = context.read<ActuatorProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.settings)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // MQTT Section
          _SectionHeader(icon: Icons.router_rounded, title: AppStrings.mqttSettings),
          const SizedBox(height: 12),
          _SettingsCard(child: Column(children: [
            TextField(controller: _hostCtrl, decoration: InputDecoration(labelText: AppStrings.brokerHost, prefixIcon: Icon(Icons.dns_outlined))),
            const SizedBox(height: 12),
            TextField(controller: _portCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppStrings.brokerPort, prefixIcon: Icon(Icons.numbers))),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(mqtt.isConnected ? Icons.link_off : Icons.link),
                  label: Text(mqtt.isConnected ? 'Disconnect' : 'Connect'),
                  onPressed: mqtt.isConnecting ? null : () {
                    if (mqtt.isConnected) {
                      mqtt.disconnect(actuator);
                    } else {
                      mqtt.updateConfig(_hostCtrl.text, int.tryParse(_portCtrl.text) ?? 1883);
                      mqtt.connect(sensor, actuator);
                    }
                  },
                ),
              ),
            ]),
            if (mqtt.isConnecting) ...[
              const SizedBox(height: 12),
              Row(children: [
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Text('Menghubungkan...', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ]),
            ],
            if (mqtt.isConnected) ...[
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.check_circle, color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Text('Terhubung ke ${mqtt.host}', style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500)),
              ]),
            ],
          ])),

          const SizedBox(height: 24),
          // Simulator Section
          _SectionHeader(icon: Icons.science_rounded, title: AppStrings.simulatorMode),
          const SizedBox(height: 12),
          _SettingsCard(child: Column(children: [
            SwitchListTile(
              title: Text(AppStrings.simulatorMode, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(AppStrings.simulatorDesc, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              value: simulator.isActive,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              onChanged: (_) => simulator.toggleSimulator(sensor, actuator),
            ),
            if (simulator.isActive) ...[
              Divider(color: Colors.grey.shade200),
              SwitchListTile(
                title: Text(AppStrings.simulateOffline, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(AppStrings.simulateOfflineDesc, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                value: simulator.simulateOffline,
                activeColor: AppColors.error,
                contentPadding: EdgeInsets.zero,
                onChanged: (_) => simulator.toggleSimulateOffline(actuator),
              ),
            ],
          ])),

          const SizedBox(height: 24),
          // Info
          _SectionHeader(icon: Icons.info_outline_rounded, title: 'Informasi'),
          const SizedBox(height: 12),
          _SettingsCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _InfoRow(label: 'Topik Sensor', value: MqttConfig.topicSensorData),
            _InfoRow(label: 'Topik Status', value: MqttConfig.topicDeviceStatus),
            _InfoRow(label: 'Topik Kontrol', value: MqttConfig.topicControlDevices),
            const SizedBox(height: 8),
            _InfoRow(label: 'Versi', value: '1.0.0'),
          ])),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(width: 8),
      Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    ]);
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text('$label: ', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}
