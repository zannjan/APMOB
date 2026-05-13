enum DeviceStatus {
  online,
  offline,
  connecting,
}

extension DeviceStatusExtension on DeviceStatus {
  String get label {
    switch (this) {
      case DeviceStatus.online:
        return 'Online';
      case DeviceStatus.offline:
        return 'Offline';
      case DeviceStatus.connecting:
        return 'Connecting...';
    }
  }

  bool get isOnline => this == DeviceStatus.online;
  bool get isOffline => this == DeviceStatus.offline;
  bool get isConnecting => this == DeviceStatus.connecting;
}
