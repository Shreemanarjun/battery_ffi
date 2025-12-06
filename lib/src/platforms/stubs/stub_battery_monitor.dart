import '../../battery_monitor.dart';
import '../../models/battery_state.dart';
import '../../models/battery_health.dart';
import '../../exceptions/battery_exception.dart';

/// Stub implementation of BatteryFfiMonitor for unsupported platforms.
///
/// This implementation throws [BatteryFfiException] for all operations,
/// indicating that battery monitoring is not available on the current platform.
class StubBatteryMonitor implements BatteryFFI {
  @override
  Future<void> initialize() async {
    throw BatteryException.unsupportedPlatform(
      'Current platform not supported',
    );
  }

  @override
  void dispose() {
    // No-op for stub implementation
  }

  @override
  int get batteryLevel => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  BatteryState? get batteryState => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  BatteryHealth? get batteryHealth =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  bool get isChargerConnected => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  double get batteryTemperature => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  double get batteryVoltage => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  int get maxChargingCurrent => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  int get batteryCapacity => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  int get chargingSpeed => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  String get chargingType => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  bool get isChargingCurrentFromApi =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  bool get isChargingSpeedFromApi => throw BatteryException.unsupportedPlatform(
    'Current platform not supported',
  );

  @override
  bool get isBatteryCapacityFromApi =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  bool get isInBatterySaveMode =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  Stream<BatteryState> get onBatteryStateChanged =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  Stream<bool> get onBatterySaverModeChanged =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  Stream<BatteryHealth> get onBatteryHealthChanged =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  Stream<bool> get onChargerConnectionChanged =>
      throw BatteryException.unsupportedPlatform(
        'Current platform not supported',
      );

  @override
  void pauseStreams() {
    // No-op for stub implementation
  }

  @override
  void resumeStreams() {
    // No-op for stub implementation
  }

  @override
  void acquireWakeLock() {
    // Wake locks are Android-specific, no-op on other platforms
  }

  @override
  void releaseWakeLock() {
    // Wake locks are Android-specific, no-op on other platforms
  }

  @override
  bool get isWakeLockHeld => false; // Wake locks are Android-specific
}
