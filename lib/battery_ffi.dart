/// A Flutter plugin for comprehensive battery monitoring across platforms.
///
/// This package provides real-time battery information including level, state,
/// health, temperature, voltage, charging information, and more. It uses
/// platform-specific APIs to deliver accurate data with fallback mechanisms.
///
/// ## Features
///
/// - **Real-time battery monitoring** via streams
/// - **Synchronous battery data access**
/// - **Cross-platform support** (Android, iOS, Windows, macOS, Linux)
/// - **Data source transparency** (API vs estimated values)
/// - **Robust error handling** and resource management
/// - **Extensible architecture** for future platform implementations
///
/// ## Usage
///
/// ```dart
/// import 'package:battery_ffi/battery_ffi.dart';
///
/// // Initialize the battery monitor
/// await BatteryFFI.instance.initialize();
///
/// // Get current battery level
/// final batteryLevel = BatteryFFI.instance.batteryLevel;
///
/// // Listen to battery state changes
/// final subscription = BatteryFFI.instance.onBatteryStateChanged.listen((state) {
///   print('Battery state: $state');
/// });
///
/// // Clean up when done
/// await subscription.cancel();
/// BatteryFFI.instance.dispose();
/// ```
///
/// ## Platform Support
///
/// | Platform | Status | Implementation |
/// |----------|--------|----------------|
/// | Android  | ✅ Complete | JNI with BroadcastReceiver |
/// | iOS      | 🚧 Planned | IOKit framework |
/// | Windows  | 🚧 Planned | Windows API |
/// | macOS    | 🚧 Planned | IOKit framework |
/// | Linux    | 🚧 Planned | UPower/DBus |
///
/// ## Architecture
///
/// The package uses a platform-specific implementation pattern:
/// - **Common API**: Unified interface across all platforms
/// - **Platform channels**: Communication between Dart and native code
/// - **Fallback mechanisms**: Estimation when exact APIs unavailable
/// - **Stream-based updates**: Real-time data with proper resource management
///
/// ## Error Handling
///
/// The package provides robust error handling:
/// - **Graceful degradation** when APIs are unavailable
/// - **Data source indicators** showing API vs estimated values
/// - **Exception safety** in all operations
/// - **Resource cleanup** to prevent memory leaks
///
/// ## Threading
///
/// All operations are designed to be thread-safe:
/// - **UI thread safety**: No blocking operations on main thread
/// - **Background processing**: Heavy operations on background isolates
/// - **Stream isolation**: Proper stream controller management
/// - **Lifecycle awareness**: Automatic cleanup on app lifecycle events
library;



// Core API exports
export 'src/battery_monitor.dart' show BatteryFFI;
export 'src/models/battery_state.dart';
export 'src/models/battery_health.dart';
export 'src/models/charging_type.dart';
export 'src/exceptions/battery_exception.dart';

// Platform-specific implementations
export 'src/platforms/android/android_battery_monitor.dart'
    if (dart.library.io) 'src/platforms/android/android_battery_monitor.dart';

// Stub implementations for other platforms (to be implemented later)
export 'src/platforms/stubs/stub_battery_monitor.dart'
    if (dart.library.io) 'src/platforms/stubs/stub_battery_monitor.dart';

// Web implementation (limited functionality)
export 'src/platforms/web/web_battery_monitor.dart'
    if (dart.library.html) 'src/platforms/web/web_battery_monitor.dart';
