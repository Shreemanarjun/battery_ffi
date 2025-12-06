import '../../battery_monitor.dart';
import '../../models/battery_state.dart';
import '../../models/battery_health.dart';
import '../../exceptions/battery_exception.dart';

/// Web implementation of BatteryFfiMonitor.
///
/// This implementation provides limited battery monitoring functionality
/// using the Battery Status API when available. Note that this API is
/// deprecated and not supported in all browsers.
class WebBatteryMonitor implements BatteryFFI {
  @override
  Future<void> initialize() async {
    // Web battery API is limited and may not be available
    // We don't throw here as the synchronous getters will handle unavailability
  }

  @override
  void dispose() {
    // No-op for web implementation
  }

  @override
  int get batteryLevel => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  BatteryState? get batteryState => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  BatteryHealth? get batteryHealth => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  bool get isChargerConnected => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  double get batteryTemperature => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  double get batteryVoltage => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  int get maxChargingCurrent => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  int get batteryCapacity => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  int get chargingSpeed => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  String get chargingType => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  bool get isChargingCurrentFromApi => false;

  @override
  bool get isChargingSpeedFromApi => false;

  @override
  bool get isBatteryCapacityFromApi => false;

  @override
  bool get isInBatterySaveMode => throw BatteryException.apiUnavailable(
    'Battery Status API not available on web',
  );

  @override
  Stream<BatteryState> get onBatteryStateChanged =>
      throw BatteryException.apiUnavailable(
        'Battery Status API not available on web',
      );

  @override
  Stream<bool> get onBatterySaverModeChanged =>
      throw BatteryException.apiUnavailable(
        'Battery Status API not available on web',
      );

  @override
  Stream<BatteryHealth> get onBatteryHealthChanged =>
      throw BatteryException.apiUnavailable(
        'Battery Status API not available on web',
      );

  @override
  Stream<bool> get onChargerConnectionChanged =>
      throw BatteryException.apiUnavailable(
        'Battery Status API not available on web',
      );

  @override
  void pauseStreams() {
    // No-op for web implementation
  }

  @override
  void resumeStreams() {
    // No-op for web implementation
  }

  @override
  void acquireWakeLock() {
    // Wake locks are Android-specific, no-op on web
  }

  @override
  void releaseWakeLock() {
    // Wake locks are Android-specific, no-op on web
  }

  @override
  bool get isWakeLockHeld => false; // Wake locks are Android-specific
}
