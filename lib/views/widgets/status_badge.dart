import 'package:flutter/material.dart';
import '../../models/device_status.dart';
import '../../utils/constants.dart';

class StatusBadge extends StatelessWidget {
  final DeviceStatus status;
  final VoidCallback? onLongPress;

  const StatusBadge({
    super.key,
    required this.status,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isOnline = status == DeviceStatus.online;
    final isConnecting = status == DeviceStatus.connecting;

    final Color bgColor;
    final Color textColor;
    final String label;
    final Widget leadingWidget;

    if (isConnecting) {
      bgColor = AppColors.secondary.withOpacity(0.12);
      textColor = AppColors.secondary;
      label = status.label;
      leadingWidget = SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(AppColors.secondary),
        ),
      );
    } else {
      bgColor = isOnline
          ? AppColors.online.withOpacity(0.12)
          : AppColors.offline.withOpacity(0.12);
      textColor = isOnline ? AppColors.online : AppColors.offline;
      label = status.label;
      leadingWidget = _PulsingDot(color: textColor, isOnline: isOnline);
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: textColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leadingWidget,
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  final bool isOnline;

  const _PulsingDot({required this.color, required this.isOnline});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isOnline) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOnline && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isOnline && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _animation,
      builder: (context, child) {
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: widget.isOnline
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(_animation.value * 0.5),
                      blurRadius: 6,
                      spreadRadius: _animation.value * 2,
                    ),
                  ]
                : null,
          ),
        );
      },
    );
  }
}
