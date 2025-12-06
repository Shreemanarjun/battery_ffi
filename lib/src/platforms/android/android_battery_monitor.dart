// Import the generated Kotlin bindings with prefix
import 'package:battery_ffi/android/kotlin_bindings.g.dart' as kotlin;
import 'package:battery_ffi/android/battery_info_android_wrapper.dart';
import '../../battery_monitor.dart';
import '../../models/battery_state.dart' as models;
import '../../models/battery_health.dart' as models;
import '../../exceptions/battery_exception.dart';

/// Android implementation of the BatteryFfiMonitor interface.
///
/// This class provides battery monitoring functionality specifically for Android devices
/// using JNI to access native Android battery APIs through the BatteryInfoAndroidWrapper.
class AndroidBatteryMonitor implements BatteryFFI {
  /// Singleton instance
  static AndroidBatteryMonitor? _instance;

  /// The underlying Android battery wrapper
  late final BatteryInfoAndroidWrapper _batteryWrapper;

  /// Private constructor for singleton
  AndroidBatteryMonitor._() {
    _batteryWrapper = BatteryInfoAndroidWrapper();
  }

  /// Get the singleton instance
  factory AndroidBatteryMonitor() {
    _instance ??= AndroidBatteryMonitor._();
    return _instance!;
  }

  @override
  Future<void> initialize() async {
    try {
      // Reset Java state to prevent stale callbacks from previous app runs
      BatteryInfoAndroidWrapper.resetJavaState();

      BatteryInfoAndroidWrapper.initialize();
    } catch (e) {
      throw BatteryException.initializationFailed(e.toString());
    }
  }

  @override
  void dispose() {
    BatteryInfoAndroidWrapper.dispose();
  }

  @override
  int get batteryLevel => _batteryWrapper.batteryLevel;

  @override
  models.BatteryState? get batteryState {
    final state = _batteryWrapper.batteryState;
    if (state == null) return null;

    // Convert from Android BatteryState enum to our standardized enum
    if (state == kotlin.BatteryState.charging) {
      return models.BatteryState.charging;
    } else if (state == kotlin.BatteryState.discharging) {
      return models.BatteryState.discharging;
    } else if (state == kotlin.BatteryState.notCharging) {
      return models.BatteryState.notCharging;
    } else if (state == kotlin.BatteryState.full) {
      return models.BatteryState.full;
    } else {
      return models.BatteryState.unknown;
    }
  }

  @override
  models.BatteryHealth? get batteryHealth {
    final health = _batteryWrapper.batteryHealth;
    if (health == null) return null;

    // Convert from Android BatteryHealth enum to our standardized enum
    if (health == kotlin.BatteryHealth.good) {
      return models.BatteryHealth.good;
    } else if (health == kotlin.BatteryHealth.overheat) {
      return models.BatteryHealth.overheat;
    } else if (health == kotlin.BatteryHealth.dead) {
      return models.BatteryHealth.dead;
    } else if (health == kotlin.BatteryHealth.over_voltage) {
      return models.BatteryHealth.overVoltage;
    } else if (health == kotlin.BatteryHealth.unspecified_failure) {
      return models.BatteryHealth.unspecifiedFailure;
    } else if (health == kotlin.BatteryHealth.cold) {
      return models.BatteryHealth.cold;
    } else {
      return models.BatteryHealth.unknown;
    }
  }

  @override
  bool get isChargerConnected => _batteryWrapper.isChargerConnected;

  @override
  double get batteryTemperature => _batteryWrapper.batteryTemperature;

  @override
  double get batteryVoltage => _batteryWrapper.batteryVoltage;

  @override
  int get maxChargingCurrent => _batteryWrapper.maxChargingCurrent;

  @override
  int get batteryCapacity => _batteryWrapper.batteryCapacity;

  @override
  int get chargingSpeed => _batteryWrapper.chargingSpeed;

  @override
  String get chargingType => _batteryWrapper.chargingType;

  @override
  bool get isChargingCurrentFromApi => _batteryWrapper.isChargingCurrentFromApi;

  @override
  bool get isChargingSpeedFromApi => _batteryWrapper.isChargingSpeedFromApi;

  @override
  bool get isBatteryCapacityFromApi => _batteryWrapper.isBatteryCapacityFromApi;

  @override
  bool get isInBatterySaveMode => _batteryWrapper.isInBatterySaveMode;

  @override
  Stream<models.BatteryState> get onBatteryStateChanged {
    return _batteryWrapper.onBatteryStateChanged.map((androidState) {
      if (androidState == kotlin.BatteryState.charging) {
        return models.BatteryState.charging;
      } else if (androidState == kotlin.BatteryState.discharging) {
        return models.BatteryState.discharging;
      } else if (androidState == kotlin.BatteryState.notCharging) {
        return models.BatteryState.notCharging;
      } else if (androidState == kotlin.BatteryState.full) {
        return models.BatteryState.full;
      } else {
        return models.BatteryState.unknown;
      }
    });
  }

  @override
  Stream<bool> get onBatterySaverModeChanged =>
      _batteryWrapper.onBatterySaverModeChanged;

  @override
  Stream<models.BatteryHealth> get onBatteryHealthChanged {
    return _batteryWrapper.onBatteryHealthChanged.map((androidHealth) {
      if (androidHealth == kotlin.BatteryHealth.good) {
        return models.BatteryHealth.good;
      } else if (androidHealth == kotlin.BatteryHealth.overheat) {
        return models.BatteryHealth.overheat;
      } else if (androidHealth == kotlin.BatteryHealth.dead) {
        return models.BatteryHealth.dead;
      } else if (androidHealth == kotlin.BatteryHealth.over_voltage) {
        return models.BatteryHealth.overVoltage;
      } else if (androidHealth == kotlin.BatteryHealth.unspecified_failure) {
        return models.BatteryHealth.unspecifiedFailure;
      } else if (androidHealth == kotlin.BatteryHealth.cold) {
        return models.BatteryHealth.cold;
      } else {
        return models.BatteryHealth.unknown;
      }
    });
  }

  @override
  Stream<bool> get onChargerConnectionChanged =>
      _batteryWrapper.onChargerConnectionChanged;

  @override
  void pauseStreams() {
    BatteryInfoAndroidWrapper.pauseStreams();
  }

  @override
  void resumeStreams() {
    BatteryInfoAndroidWrapper.resumeStreams();
  }

  @override
  void acquireWakeLock() {
    BatteryInfoAndroidWrapper.acquireWakeLock();
  }

  @override
  void releaseWakeLock() {
    BatteryInfoAndroidWrapper.releaseWakeLock();
  }

  @override
  bool get isWakeLockHeld => BatteryInfoAndroidWrapper.isWakeLockHeld();
}
