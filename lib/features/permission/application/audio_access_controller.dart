import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';

final audioPermissionGatewayProvider = Provider<AudioPermissionGateway>(
  (ref) => throw UnimplementedError('audioPermissionGatewayProvider not bound'),
);

final audioAccessProvider =
    AsyncNotifierProvider<AudioAccessController, AudioAccess>(
      AudioAccessController.new,
    );

class AudioAccessController extends AsyncNotifier<AudioAccess> {
  AudioPermissionGateway get _gateway =>
      ref.read(audioPermissionGatewayProvider);

  @override
  Future<AudioAccess> build() =>
      ref.watch(audioPermissionGatewayProvider).status();

  Future<void> request() async {
    state = AsyncData(await _gateway.request());
  }

  /// Re-reads the status, e.g. when returning from system settings.
  Future<void> refresh() async {
    final next = await _gateway.status();
    if (state.value != next) state = AsyncData(next);
  }

  Future<void> openSystemSettings() => _gateway.openSystemSettings();
}
