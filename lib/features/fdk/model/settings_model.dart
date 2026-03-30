class SystemStatus {
  final bool offlineReady;
  final double storageUsedGB;
  final double storageTotalGB;

  SystemStatus({
    required this.offlineReady,
    required this.storageUsedGB,
    required this.storageTotalGB,
  });
}

class AppInfo {
  final String version;
  final String lastBackup;

  AppInfo({required this.version, required this.lastBackup});
}