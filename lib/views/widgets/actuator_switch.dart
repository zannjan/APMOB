import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class ActuatorSwitch extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isOn;
  final bool isEnabled;
  final VoidCallback onToggle;
  final VoidCallback? onDisabledTap;

  const ActuatorSwitch({
    super.key,
    required this.title,
    required this.icon,
    required this.isOn,
    required this.isEnabled,
    required this.onToggle,
    this.onDisabledTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? null : onDisabledTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isEnabled
                ? (isOn ? AppColors.primary.withOpacity(0.4) : Colors.grey.shade200)
                : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isEnabled
                      ? (isOn
                          ? AppColors.primary.withOpacity(0.12)
                          : Colors.grey.shade100)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isEnabled
                      ? (isOn ? AppColors.primary : AppColors.textSecondary)
                      : Colors.grey.shade400,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              // Title and status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isEnabled
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEnabled
                          ? (isOn ? 'Aktif' : 'Nonaktif')
                          : 'Tidak tersedia',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: isEnabled
                            ? (isOn ? AppColors.primary : AppColors.textSecondary)
                            : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              // Switch
              IgnorePointer(
                ignoring: !isEnabled,
                child: AnimatedOpacity(
                  opacity: isEnabled ? 1.0 : 0.4,
                  duration: const Duration(milliseconds: 300),
                  child: Switch(
                    value: isOn,
                    onChanged: isEnabled ? (_) => onToggle() : null,
                    activeColor: AppColors.primary,
                    activeTrackColor: AppColors.primary.withOpacity(0.4),
                    inactiveThumbColor: Colors.grey.shade400,
                    inactiveTrackColor: Colors.grey.shade300,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
