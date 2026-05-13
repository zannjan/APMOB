import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/actuator_provider.dart';
import '../../providers/simulator_provider.dart';
import '../../utils/constants.dart';
import '../widgets/sensor_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/actuator_switch.dart';
import '../widgets/sensor_chart.dart';
import '../widgets/app_drawer.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showOfflineSnack(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.offlineWarning),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sensor = context.watch<SensorProvider>();
    final actuator = context.watch<ActuatorProvider>();
    final simulator = context.watch<SimulatorProvider>();
    final data = sensor.currentData;
    final isOnline = actuator.isDeviceOnline;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.appName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: StatusBadge(
              status: actuator.deviceStatus,
              onLongPress: () {
                // Hidden simulator toggle
                final simProv = context.read<SimulatorProvider>();
                final senProv = context.read<SensorProvider>();
                final actProv = context.read<ActuatorProvider>();
                simProv.toggleSimulator(senProv, actProv);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(simProv.isActive ? 'Simulator diaktifkan' : 'Simulator dimatikan'),
                    backgroundColor: simProv.isActive ? AppColors.primary : AppColors.textSecondary,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Simulator banner
            if (simulator.isActive)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppColors.simulatorBanner,
                child: Row(children: [
                  Icon(Icons.build_circle, color: AppColors.simulatorBannerText, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(AppStrings.simulatorActive, style: TextStyle(color: AppColors.simulatorBannerText, fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Sensor Monitoring
                  _SectionTitle(title: AppStrings.sensorMonitoring),
                  const SizedBox(height: 12),

                  // Sensor Cards Grid
                  LayoutBuilder(builder: (context, constraints) {
                    final crossCount = constraints.maxWidth > 600 ? 4 : 2;
                    final ratio = constraints.maxWidth > 600 ? 1.4 : 1.15;
                    return GridView.count(
                      crossAxisCount: crossCount,
                      childAspectRatio: ratio,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        SensorCard(
                          title: AppStrings.temperature,
                          value: data.temperature.toStringAsFixed(1),
                          unit: '°C',
                          icon: Icons.thermostat_rounded,
                          accentColor: AppColors.tempColor,
                        ),
                        SensorCard(
                          title: AppStrings.humidity,
                          value: data.humidity.toStringAsFixed(1),
                          unit: '%',
                          icon: Icons.water_drop_rounded,
                          accentColor: AppColors.humidityColor,
                        ),
                        SensorCard(
                          title: AppStrings.soilMoisture,
                          value: data.soilMoisture.toStringAsFixed(1),
                          unit: '%',
                          icon: Icons.grass_rounded,
                          accentColor: AppColors.soilColor,
                        ),
                        SensorCard(
                          title: AppStrings.lightIntensity,
                          value: data.lightIntensity.toStringAsFixed(0),
                          unit: 'Lux',
                          icon: Icons.wb_sunny_rounded,
                          accentColor: AppColors.ldrColor,
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 28),
                  // Section: Historical Data
                  _SectionTitle(title: AppStrings.historicalData),
                  const SizedBox(height: 12),

                  // 4 separate charts
                  SensorChart(title: AppStrings.temperature, data: sensor.tempHistory, lineColor: AppColors.tempColor, unit: '°C'),
                  const SizedBox(height: 12),
                  SensorChart(title: AppStrings.humidity, data: sensor.humidityHistory, lineColor: AppColors.humidityColor, unit: '%'),
                  const SizedBox(height: 12),
                  SensorChart(title: AppStrings.soilMoisture, data: sensor.soilHistory, lineColor: AppColors.soilColor, unit: '%'),
                  const SizedBox(height: 12),
                  SensorChart(title: AppStrings.lightIntensity, data: sensor.ldrHistory, lineColor: AppColors.ldrColor, unit: 'Lux'),

                  const SizedBox(height: 28),
                  // Section: Actuator Control
                  _SectionTitle(title: AppStrings.actuatorControl),
                  const SizedBox(height: 12),

                  ActuatorSwitch(
                    title: AppStrings.waterPump,
                    icon: Icons.water_rounded,
                    isOn: actuator.pumpOn,
                    isEnabled: isOnline,
                    onToggle: () { actuator.togglePump(); },
                    onDisabledTap: () => _showOfflineSnack(context),
                  ),
                  const SizedBox(height: 10),
                  ActuatorSwitch(
                    title: AppStrings.lamp,
                    icon: Icons.lightbulb_rounded,
                    isOn: actuator.lampOn,
                    isEnabled: isOnline,
                    onToggle: () { actuator.toggleLamp(); },
                    onDisabledTap: () => _showOfflineSnack(context),
                  ),
                  const SizedBox(height: 10),
                  ActuatorSwitch(
                    title: AppStrings.humidifier,
                    icon: Icons.air_rounded,
                    isOn: actuator.humidifierOn,
                    isEnabled: isOnline,
                    onToggle: () { actuator.toggleHumidifier(); },
                    onDisabledTap: () => _showOfflineSnack(context),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 4, height: 22,
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 10),
      Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    ]);
  }
}
