enum AudioAccess {
  granted,

  /// Not granted yet, or declined once: the system dialog can still be shown.
  denied,

  /// Declined with "don't ask again": only system settings can change it.
  blocked,
}

abstract interface class AudioPermissionGateway {
  Future<AudioAccess> status();
  Future<AudioAccess> request();
  Future<bool> openSystemSettings();
}
