import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';
import 'package:permission_handler/permission_handler.dart';

/// Android 13 (API 33) split storage access into per-media permissions:
/// READ_MEDIA_AUDIO there, READ_EXTERNAL_STORAGE before.
class DeviceAudioPermission implements AudioPermissionGateway {
  new({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfo;
  Permission? _permission;

  Future<Permission> _resolve() async {
    if (_permission case final cached?) return cached;
    var permission = Permission.storage;
    if (Platform.isAndroid) {
      final info = await _deviceInfo.androidInfo;
      if (info.version.sdkInt >= 33) permission = Permission.audio;
    }
    return _permission = permission;
  }

  @override
  Future<AudioAccess> status() async => _map(await (await _resolve()).status);

  @override
  Future<AudioAccess> request() async =>
      _map(await (await _resolve()).request());

  @override
  Future<bool> openSystemSettings() => openAppSettings();

  AudioAccess _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => AudioAccess.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => AudioAccess.blocked,
    PermissionStatus.denied => AudioAccess.denied,
  };
}
