/// Unified battery monitoring interface for all platforms.
///
/// This abstract class defines the common API that all platform-specific
/// implementations must provide. It offers both synchronous access to
/// current battery data and asynchronous streams for real-time updates.
///
/// ## Usage
///
/// ```dart
/// // Get the platform-specific implementation
/// final battery = BatteryMonitor.instance;
///
/// // Access current battery level
/// final level = battery.batteryLevel;
///
/// // Listen to battery state changes
/// final subscription = battery.onBatteryStateChanged.listen((state) {
///   print('Battery state: $state');
/// });
///
/// // Clean up
/// await subscription.cancel();
/// battery.dispose();
///
library;

import 'models/battery_state.dart';
import 'models/battery_health.dart';
import 'platforms/android/android_battery_monitor.dart'
    if (dart.library.io) 'platforms/android/android_battery_monitor.dart';
import 'platforms/stubs/stub_battery_monitor.dart'
    if (dart.library.io) 'platforms/stubs/stub_battery_monitor.dart';
import 'platforms/web/web_battery_monitor.dart'
    if (dart.library.html) 'platforms/web/web_battery_monitor.dart';

abstract class BatteryFFI {
  /// Singleton instance - platform-specific implementation
  static BatteryFFI get instance => _getInstance();

  static BatteryFFI _getInstance() {
    // Try to use Android implementation first
    try {
      return AndroidBatteryMonitor();
    } catch (e) {
      // Try web implementation
      try {
        return WebBatteryMonitor();
      } catch (e) {
        // Fall back to stub implementation for unsupported platforms
        return StubBatteryMonitor();
      }
    }
  }

  /// Initialize the battery monitor.
  ///
  /// This should be called once at app startup to set up the monitoring system.
  /// Returns a Future that completes when initialization is done.
  Future<void> initialize();

  /// Dispose of resources used by the battery monitor.
  ///
  /// This should be called when the app is closing to clean up native resources.
  void dispose();

  // Synchronous Properties

  /// Current battery level as a percentage (0-100).
  int get batteryLevel;

  /// Current battery state (charging, discharging, full, etc.).
  BatteryState? get batteryState;

  /// Current battery health status.
  BatteryHealth? get batteryHealth;

  /// Whether a charger is currently connected.
  bool get isChargerConnected;

  /// Current battery temperature in Celsius.
  double get batteryTemperature;

  /// Current battery voltage in Volts.
  double get batteryVoltage;

  /// Maximum charging current in milliamperes.
  int get maxChargingCurrent;

  /// Battery capacity in microampere-hours (μAh).
  int get batteryCapacity;

  /// Current charging speed in Watts.
  int get chargingSpeed;

  /// Current charging type (AC, USB, Wireless, None).
  String get chargingType;

  // Data Source Indicators

  /// Whether the charging current value comes from API or estimation.
  bool get isChargingCurrentFromApi;

  /// Whether the charging speed value comes from API or estimation.
  bool get isChargingSpeedFromApi;

  /// Whether the battery capacity value comes from API or estimation.
  bool get isBatteryCapacityFromApi;

  // Asynchronous Properties

  /// Future that resolves to whether battery saver mode is enabled.
  Future<bool> get isInBatterySaveMode;

  // Stream Properties

  /// Stream of battery state changes.
  Stream<BatteryState> get onBatteryStateChanged;

  /// Stream of battery saver mode changes.
  Stream<bool> get onBatterySaverModeChanged;

  /// Stream of battery health changes.
  Stream<BatteryHealth> get onBatteryHealthChanged;

  /// Stream of charger connection changes.
  Stream<bool> get onChargerConnectionChanged;

  // Utility Methods

  /// Temporarily pause stream updates during rapid operations.
  ///
  /// This can help prevent JNI overload when performing many rapid refresh operations.
  void pauseStreams();

  /// Resume stream updates after pausing.
  void resumeStreams();
}
