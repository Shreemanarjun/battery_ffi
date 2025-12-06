import 'dart:async';

import 'package:battery_ffi/android/kotlin_bindings.g.dart';
import 'package:jni/jni.dart';

class BatteryInfoAndroidWrapper {
  BatterySpec? _instance;
  StreamController<BatteryState>? _batteryStateController;
  StreamController<bool>? _batterySaverController;
  StreamController<BatteryHealth>? _batteryHealthController;
  StreamController<bool>? _chargerConnectionController;
  BatteryStateCallbackImpl? _callback;
  bool _isDisposed = false; // Flag to prevent double disposal
  bool _isPaused =
      false; // Flag to pause stream updates during rapid operations

  // Private constructor for singleton
  BatteryInfoAndroidWrapper._();

  // Singleton instance
  static BatteryInfoAndroidWrapper? _singleton;

  // Factory method to get singleton instance
  factory BatteryInfoAndroidWrapper() {
    // Reset singleton if it was disposed
    if (_singleton?._isDisposed ?? false) {
      _singleton = null;
    }
    _singleton ??= BatteryInfoAndroidWrapper._();
    return _singleton!;
  }

  // Reset Java state (call this on app restart to prevent stale callbacks)
  static void resetJavaState() {
    try {
      BatterySpec.reset();
    } catch (e) {
      // Reset failed, continue
    }
  }

  // Initialize method to set up context (call this once at app start)
  static void initialize() {
    // Initialize the singleton instance
    BatteryInfoAndroidWrapper();
    // Context will be set lazily when first accessed
  }

  // Dispose method to clean up resources (call this when app is closing)
  static void dispose() {
    final instance = BatteryInfoAndroidWrapper._singleton;
    if (instance != null && !instance._isDisposed) {
      instance._dispose();
    }
  }

  // Pause streams temporarily during rapid operations
  static void pauseStreams() {
    final instance = BatteryInfoAndroidWrapper._singleton;
    if (instance != null && !instance._isDisposed) {
      instance._pauseStreams();
    }
  }

  // Resume streams after rapid operations
  static void resumeStreams() {
    final instance = BatteryInfoAndroidWrapper._singleton;
    if (instance != null && !instance._isDisposed) {
      instance._resumeStreams();
    }
  }

  // Acquire wake lock for continuous battery monitoring
  static void acquireWakeLock() {
    // Call the Java method to acquire wake lock
    try {
      BatterySpec.acquireWakeLock();
    } catch (e) {
      // Wake lock acquisition failed, continue without it
    }
  }

  // Release wake lock
  static void releaseWakeLock() {
    // Call the Java method to release wake lock
    try {
      BatterySpec.releaseWakeLock();
    } catch (e) {
      // Wake lock release failed, continue
    }
  }

  // Check if wake lock is currently held
  static bool isWakeLockHeld() {
    try {
      return BatterySpec.isWakeLockHeld();
    } catch (e) {
      return false;
    }
  }

  // Start foreground battery monitoring service
  static void startBatteryMonitoringService() {
    try {
      // This would need to be implemented with platform channels
      // For now, we'll rely on wake locks for background monitoring
    } catch (e) {
      // Service start failed
    }
  }

  // Stop foreground battery monitoring service
  static void stopBatteryMonitoringService() {
    try {
      // This would need to be implemented with platform channels
      // For now, we'll rely on wake locks for background monitoring
    } catch (e) {
      // Service stop failed
    }
  }

  void _pauseStreams() {
    if (_isDisposed) return;
    _isPaused = true;
  }

  void _resumeStreams() {
    if (_isDisposed) return;
    _isPaused = false;
  }

  void _dispose() {
    if (_isDisposed) return; // Prevent double disposal

    try {
      // Mark as disposed first to prevent new callbacks
      _isDisposed = true;

      // Close all stream controllers with error handling
      _batteryStateController?.close().catchError((_) {});
      _batterySaverController?.close().catchError((_) {});
      _batteryHealthController?.close().catchError((_) {});
      _chargerConnectionController?.close().catchError((_) {});

      // Unregister Java callback with error handling
      if (_callback != null) {
        try {
          BatterySpec.unregisterBatteryCallback(_callback!.javaCallback);
        } catch (e) {
          // Ignore errors during cleanup
        }
        _callback = null;
      }
    } catch (e) {
      // Ignore all errors during disposal to prevent crashes
    } finally {
      // Always reset state even if errors occurred
      _batteryStateController = null;
      _batterySaverController = null;
      _batteryHealthController = null;
      _chargerConnectionController = null;
      _instance = null;
    }
  }

  BatterySpec get instance {
    final context = Jni.androidApplicationContext;
    _instance ??= BatterySpec();
    _instance?.setContext(context);
    return _instance!;
  }

  // Non-streamable properties
  int get batteryLevel => instance.getBatteryLevel();
  BatteryState? get batteryState => instance.getBatteryState();
  BatteryHealth? get batteryHealth => instance.getBatteryHealth();
  bool get isChargerConnected =>
      instance.isChargerConnected()?.booleanValue() ?? false;
  double get batteryTemperature =>
      instance.getBatteryTemperature() /
      10.0; // Convert from tenths of degree Celsius
  double get batteryVoltage =>
      instance.getBatteryVoltage() / 1000.0; // Convert from millivolts to volts
  int get maxChargingCurrent => instance.getMaxChargingCurrent();
  int get batteryCapacity =>
      instance.getBatteryCapacity(); // in microampere-hours (μAh)
  int get chargingSpeed => instance.getChargingSpeed(); // in watts
  String get chargingType =>
      instance.getChargingType()?.toDartString() ??
      'None'; // AC, USB, Wireless, None

  // Data source indicators
  bool get isChargingCurrentFromApi => instance.isChargingCurrentFromApi();
  bool get isChargingSpeedFromApi => instance.isChargingSpeedFromApi();
  bool get isBatteryCapacityFromApi => instance.isBatteryCapacityFromApi();

  bool get isInBatterySaveMode {
    final result = instance.isInBatterySaveMode();
    return result?.booleanValue() ?? false;
  }

  // Streamable properties
  Stream<BatteryState> get onBatteryStateChanged {
    if (_isDisposed) {
      // Return empty stream if disposed
      return const Stream<BatteryState>.empty();
    }
    _batteryStateController ??= StreamController<BatteryState>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _batteryStateController!.stream;
  }

  Stream<bool> get onBatterySaverModeChanged {
    if (_isDisposed) {
      // Return empty stream if disposed
      return const Stream<bool>.empty();
    }
    _batterySaverController ??= StreamController<bool>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _batterySaverController!.stream;
  }

  Stream<BatteryHealth> get onBatteryHealthChanged {
    if (_isDisposed) {
      // Return empty stream if disposed
      return const Stream<BatteryHealth>.empty();
    }
    _batteryHealthController ??= StreamController<BatteryHealth>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _batteryHealthController!.stream;
  }

  Stream<bool> get onChargerConnectionChanged {
    if (_isDisposed) {
      // Return empty stream if disposed
      return const Stream<bool>.empty();
    }
    _chargerConnectionController ??= StreamController<bool>.broadcast(
      onListen: _startListening,
      onCancel: _stopListening,
    );
    return _chargerConnectionController!.stream;
  }

  void _startListening() {
    if (_isDisposed) return; // Don't start listening if disposed

    try {
      _callback ??= BatteryStateCallbackImpl(_onBatteryStateChanged);
      BatterySpec.registerBatteryCallback(_callback!.javaCallback);
    } catch (e) {
      // Ignore errors during listening setup
    }
  }

  void _stopListening() {
    if (_isDisposed) return; // Don't stop listening if already disposed

    try {
      if (_callback != null) {
        BatterySpec.unregisterBatteryCallback(_callback!.javaCallback);
        _callback = null;
      }
    } catch (e) {
      // Ignore errors during callback unregistration
    }

    // Close controllers safely
    _batteryStateController?.close().catchError((_) {});
    _batteryStateController = null;
    _batterySaverController?.close().catchError((_) {});
    _batterySaverController = null;
    _batteryHealthController?.close().catchError((_) {});
    _batteryHealthController = null;
    _chargerConnectionController?.close().catchError((_) {});
    _chargerConnectionController = null;
  }

  void _onBatteryStateChanged(
    BatteryState? state,
    int level,
    bool? isBatterySaverMode,
    BatteryHealth? batteryHealth,
    bool? isChargerConnected,
    int temperature,
    int voltage,
    int maxChargingCurrent,
    int batteryCapacity,
    int chargingSpeed,
    JString? chargingType,
  ) {
    if (_isDisposed || _isPaused) {
      return; // Don't process callbacks if disposed or paused
    }

    try {
      // Update battery state stream with error handling
      if (state != null &&
          _batteryStateController != null &&
          !_batteryStateController!.isClosed) {
        _batteryStateController!.add(state);
      }

      // Update battery saver mode stream with error handling
      if (isBatterySaverMode != null &&
          _batterySaverController != null &&
          !_batterySaverController!.isClosed) {
        _batterySaverController!.add(isBatterySaverMode);
      }

      // Update battery health stream with error handling
      if (batteryHealth != null &&
          _batteryHealthController != null &&
          !_batteryHealthController!.isClosed) {
        _batteryHealthController!.add(batteryHealth);
      }

      // Update charger connection stream with error handling
      if (isChargerConnected != null &&
          _chargerConnectionController != null &&
          !_chargerConnectionController!.isClosed) {
        _chargerConnectionController!.add(isChargerConnected);
      }
    } catch (e) {
      // Silently ignore callback errors to prevent crashes
      // This can happen during rapid state changes or disposal
    }
  }
}

// Implementation of the Java BatteryStateCallback interface
class BatteryStateCallbackImpl {
  final void Function(
    BatteryState?,
    int,
    bool?,
    BatteryHealth?,
    bool?,
    int,
    int,
    int,
    int,
    int,
    JString?,
  )
  _callback;

  BatteryStateCallbackImpl(this._callback);

  late final BatteryStateCallback _javaCallback =
      BatteryStateCallback.implement(
        $BatteryStateCallback(
          onBatteryStateChanged:
              (
                BatteryState? newState,
                int batteryLevel,
                bool isBatterySaverMode,
                BatteryHealth? batteryHealth,
                bool isChargerConnected,
                int temperature,
                int voltage,
                int maxChargingCurrent,
                int batteryCapacity,
                int chargingSpeed,
                JString? chargingType,
              ) {
                _callback(
                  newState,
                  batteryLevel,
                  isBatterySaverMode,
                  batteryHealth,
                  isChargerConnected,
                  temperature,
                  voltage,
                  maxChargingCurrent,
                  batteryCapacity,
                  chargingSpeed,
                  chargingType,
                );
              },
        ),
      );

  BatteryStateCallback get javaCallback => _javaCallback;
}
