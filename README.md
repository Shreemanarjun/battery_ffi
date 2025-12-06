# Battery FFI

<p align="center">
  <img src="https://zmozkivkhopoeutpnnum.supabase.co/storage/v1/object/public/images/batte/battery_c_ffi.png" alt="Battery FFI Logo" width="200"/>
</p>

<p align="center">
  <a href="https://pub.dev/packages/battery_ffi"><img src="https://img.shields.io/pub/v/battery_ffi.svg" alt="pub package"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License: MIT"></a>
</p>

A comprehensive Flutter plugin for real-time battery monitoring across platforms using FFI (Foreign Function Interface) and JNI (Java Native Interface) for optimal performance.

## 🚀 Features

- **Real-time battery monitoring** with live stream updates
- **Cross-platform support** (Android, iOS, Windows, macOS, Linux, Web)
- **High-performance FFI/JNI implementation** for direct native access
- **Comprehensive battery data** including level, state, health, temperature, voltage
- **Charging information** with current, speed, and type detection
- **Data source transparency** (API vs estimated values)
- **Robust error handling** with detailed recovery suggestions
- **Resource management** with automatic cleanup
- **Battery saver mode detection**
- **Stream-based architecture** for reactive programming

## 📦 Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  battery_ffi: ^0.0.1
```

Then run:

```bash
flutter pub get
```

## 🔧 Platform Setup

### Android

No additional permissions required. The plugin uses standard Android BatteryManager APIs that are available to all applications without special permissions.

**Background Monitoring**: Stream updates may be limited when the app is in the background or the device screen is off due to Android's battery optimization features. For continuous background monitoring, use wake locks:

```dart
// Acquire wake lock for continuous monitoring
BatteryFFI.instance.acquireWakeLock();

// Your battery monitoring code here...

// Release wake lock when done
BatteryFFI.instance.releaseWakeLock();
```

**Note**: Wake locks prevent the device from entering deep sleep modes. Use them sparingly and always release them to avoid battery drain.

### iOS

No additional setup required - iOS permissions are handled automatically.

### Windows/macOS/Linux

No additional setup required for desktop platforms.

## 📚 Quick Start

### Basic Usage

```dart
import 'package:battery_ffi/battery_ffi.dart';

void main() async {
  // Initialize the battery monitor
  await BatteryFFI.instance.initialize();

  // Get current battery level
  final level = BatteryFFI.instance.batteryLevel;
  print('Battery Level: $level%');

  // Get battery state
  final state = BatteryFFI.instance.batteryState;
  print('Battery State: ${state?.displayName}');

  // Clean up when done
  BatteryFFI.instance.dispose();
}
```

### Real-time Monitoring with Streams

```dart
import 'package:battery_ffi/battery_ffi.dart';

class BatteryMonitorWidget extends StatefulWidget {
  @override
  _BatteryMonitorWidgetState createState() => _BatteryMonitorWidgetState();
}

class _BatteryMonitorWidgetState extends State<BatteryMonitorWidget> {
  late StreamSubscription<BatteryState> _stateSubscription;
  late StreamSubscription<bool> _chargerSubscription;

  BatteryState? _currentState;
  bool _isCharging = false;

  @override
  void initState() {
    super.initState();
    _initializeBatteryMonitoring();
  }

  Future<void> _initializeBatteryMonitoring() async {
    // Initialize battery monitoring
    await BatteryFFI.instance.initialize();

    // Listen to battery state changes
    _stateSubscription = BatteryFFI.instance.onBatteryStateChanged.listen(
      (state) => setState(() => _currentState = state),
    );

    // Listen to charger connection changes
    _chargerSubscription = BatteryFFI.instance.onChargerConnectionChanged.listen(
      (isConnected) => setState(() => _isCharging = isConnected),
    );
  }

  @override
  void dispose() {
    _stateSubscription.cancel();
    _chargerSubscription.cancel();
    BatteryFFI.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Battery State: ${_currentState?.displayName ?? 'Unknown'}'),
        Text('Charging: ${_isCharging ? 'Yes' : 'No'}'),
        Text('Level: ${BatteryFFI.instance.batteryLevel}%'),
      ],
    );
  }
}
```

### Advanced Battery Information

```dart
import 'package:battery_ffi/battery_ffi.dart';

Future<void> printDetailedBatteryInfo() async {
  final battery = BatteryFFI.instance;

  print('=== Battery Information ===');
  print('Level: ${battery.batteryLevel}%');
  print('State: ${battery.batteryState?.displayName}');
  print('Health: ${battery.batteryHealth?.displayName}');
  print('Temperature: ${battery.batteryTemperature}°C');
  print('Voltage: ${battery.batteryVoltage}V');
  print('Charging Current: ${battery.maxChargingCurrent}mA');
  print('Battery Capacity: ${battery.batteryCapacity}μAh');
  print('Charging Speed: ${battery.chargingSpeed}W');
  print('Charging Type: ${battery.chargingType}');

  // Data source indicators
  print('Current from API: ${battery.isChargingCurrentFromApi}');
  print('Capacity from API: ${battery.isBatteryCapacityFromApi}');

  // Battery saver mode (sync)
  final isSaverMode = battery.isInBatterySaveMode;
  print('Battery Saver Mode: $isSaverMode');
}
```

### Error Handling

```dart
import 'package:battery_ffi/battery_ffi.dart';

Future<void> safeBatteryMonitoring() async {
  try {
    await BatteryFFI.instance.initialize();

    final level = BatteryFFI.instance.batteryLevel;
    print('Battery level: $level%');

  } on BatteryException catch (e) {
    print('Battery monitoring error: ${e.message}');
    print('Error type: ${e.type.description}');

    if (e.recoverySuggestion != null) {
      print('Recovery suggestion: ${e.recoverySuggestion}');
    }

    // Handle specific error types
    switch (e.type) {
      case BatteryErrorType.unsupportedPlatform:
        // Show platform not supported message
        break;
      case BatteryErrorType.permissionDenied:
        // Request permissions or show settings
        break;
      case BatteryErrorType.apiUnavailable:
        // Fall back to alternative implementation
        break;
      default:
        // Handle other errors
        break;
    }
  } catch (e) {
    print('Unexpected error: $e');
  } finally {
    BatteryFFI.instance.dispose();
  }
}
```

### Performance Optimization

```dart
import 'package:battery_ffi/battery_ffi.dart';

class OptimizedBatteryWidget extends StatefulWidget {
  @override
  _OptimizedBatteryWidgetState createState() => _OptimizedBatteryWidgetState();
}

class _OptimizedBatteryWidgetState extends State<OptimizedBatteryWidget> {
  Timer? _rapidUpdateTimer;

  @override
  void initState() {
    super.initState();
    _startOptimizedMonitoring();
  }

  void _startOptimizedMonitoring() {
    // For rapid updates, pause streams to prevent overload
    BatteryFFI.instance.pauseStreams();

    // Use timer for controlled updates
    _rapidUpdateTimer = Timer.periodic(Duration(milliseconds: 100), (_) {
      setState(() {
        // Direct property access is faster than streams for rapid updates
        final level = BatteryFFI.instance.batteryLevel;
        final voltage = BatteryFFI.instance.batteryVoltage;
        // Update UI with latest values
      });
    });
  }

  @override
  void dispose() {
    _rapidUpdateTimer?.cancel();
    BatteryFFI.instance.resumeStreams(); // Resume normal streaming
    BatteryFFI.instance.dispose();
    super.dispose();
  }
}
```

## 🎯 API Reference

### BatteryFFI (Main Class)

The main battery monitoring interface with singleton access.

```dart
// Get the platform-specific instance
BatteryFFI battery = BatteryFFI.instance;

// Initialize monitoring
await battery.initialize();

// Clean up resources
battery.dispose();
```

### Synchronous Properties

| Property | Type | Description |
|----------|------|-------------|
| `batteryLevel` | `int` | Current battery level (0-100%) |
| `batteryState` | `BatteryState?` | Current charging state |
| `batteryHealth` | `BatteryHealth?` | Battery health status |
| `isChargerConnected` | `bool` | Whether charger is connected |
| `batteryTemperature` | `double` | Temperature in Celsius |
| `batteryVoltage` | `double` | Voltage in Volts |
| `maxChargingCurrent` | `int` | Maximum charging current (mA) |
| `batteryCapacity` | `int` | Battery capacity (μAh) |
| `chargingSpeed` | `int` | Current charging speed (W) |
| `chargingType` | `String` | Charger type (AC, USB, etc.) |

### Data Source Indicators

| Property | Type | Description |
|----------|------|-------------|
| `isChargingCurrentFromApi` | `bool` | Whether current value is from API |
| `isChargingSpeedFromApi` | `bool` | Whether speed value is from API |
| `isBatteryCapacityFromApi` | `bool` | Whether capacity value is from API |

### Synchronous Properties

| Property | Type | Description |
|----------|------|-------------|
| `isInBatterySaveMode` | `bool` | Battery saver mode status |

### Stream Properties

| Stream | Type | Description |
|--------|------|-------------|
| `onBatteryStateChanged` | `Stream<BatteryState>` | Battery state changes |
| `onBatterySaverModeChanged` | `Stream<bool>` | Battery saver mode changes |
| `onBatteryHealthChanged` | `Stream<BatteryHealth>` | Battery health changes |
| `onChargerConnectionChanged` | `Stream<bool>` | Charger connection changes |

### Utility Methods

| Method | Description |
|--------|-------------|
| `pauseStreams()` | Temporarily pause stream updates |
| `resumeStreams()` | Resume stream updates |
| `acquireWakeLock()` | Acquire wake lock for continuous monitoring (Android only) |
| `releaseWakeLock()` | Release wake lock (Android only) |
| `isWakeLockHeld` | Check if wake lock is currently held (Android only) |

### BatteryState Enum

```dart
enum BatteryState {
  charging,     // Battery is charging
  discharging,  // Battery is discharging
  notCharging,  // Plugged in but not charging
  full,         // Battery is fully charged
  unknown       // State is unknown
}

// Usage
final state = BatteryFFI.instance.batteryState;
print(state?.displayName);  // "Charging"
print(state?.iconName);     // "battery_charging_full"
```

### BatteryHealth Enum

```dart
enum BatteryHealth {
  good,              // Battery is healthy
  overheat,          // Battery is overheating
  dead,              // Battery is dead
  overVoltage,       // Over voltage condition
  unspecifiedFailure,// Unspecified failure
  cold,              // Battery is cold
  unknown            // Health status unknown
}

// Usage
final health = BatteryFFI.instance.batteryHealth;
print(health?.displayName);  // "Good"
print(health?.colorName);    // "green"
print(health?.isProblematic); // false
```

### BatteryException

Custom exception class with detailed error information.

```dart
try {
  await BatteryFFI.instance.initialize();
} on BatteryException catch (e) {
  print('Error: ${e.message}');
  print('Type: ${e.type.description}');
  print('Recovery: ${e.recoverySuggestion}');
}
```

## 🔧 Best Practices

### 1. Initialization and Cleanup

Always initialize the battery monitor and clean up resources:

```dart
@override
void initState() {
  super.initState();
  BatteryFFI.instance.initialize();
}

@override
void dispose() {
  BatteryFFI.instance.dispose();
  super.dispose();
}
```

### 2. Stream Management

Cancel stream subscriptions to prevent memory leaks:

```dart
late StreamSubscription _subscription;

@override
void initState() {
  super.initState();
  _subscription = BatteryFFI.instance.onBatteryStateChanged.listen((state) {
    // Handle state changes
  });
}

@override
void dispose() {
  _subscription.cancel();
  super.dispose();
}
```

### 3. Error Handling

Implement comprehensive error handling:

```dart
try {
  final level = BatteryFFI.instance.batteryLevel;
} on BatteryException catch (e) {
  // Handle battery-specific errors
  switch (e.type) {
    case BatteryErrorType.permissionDenied:
      // Request permissions
      break;
    case BatteryErrorType.unsupportedPlatform:
      // Show fallback UI
      break;
    default:
      // Handle other errors
      break;
  }
}
```

### 4. Performance Considerations

- Use streams for real-time updates
- Use direct property access for one-time reads
- Pause streams during rapid operations
- Consider battery impact on mobile devices

### 5. Platform-Specific Behavior

Different platforms may provide different levels of information:

- **Android**: Full battery information via JNI
- **iOS**: Limited information due to platform restrictions
- **Desktop**: Basic information where available
- **Web**: Limited support (deprecated Battery Status API)

## 🏗️ Architecture

The library uses a platform-specific implementation pattern:

```
BatteryFFI (Abstract Interface)
├── AndroidBatteryMonitor (Android - JNI)
├── StubBatteryMonitor (Fallback)
└── WebBatteryMonitor (Web - Limited)
```

## 📋 Platform Support

| Platform | Status | Implementation | Features |
|----------|--------|----------------|----------|
| Android | ✅ Complete | JNI with BroadcastReceiver | Full battery monitoring |
| iOS | 🚧 Planned | IOKit framework | Limited monitoring |
| Windows | 🚧 Planned | Windows API | Basic monitoring |
| macOS | 🚧 Planned | IOKit framework | Basic monitoring |
| Linux | 🚧 Planned | UPower/DBus | Basic monitoring |
| Web | ⚠️ Limited | Battery Status API | Minimal support |

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License.

**Copyright (c) 2025 Shreeman Arjun Sahu**

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

See the [LICENSE](LICENSE) file for the complete license text.

## 🔗 Links

- [Pub.dev Package](https://pub.dev/packages/battery_ffi)
- [GitHub Repository](https://github.com/Shreemanarjun/battery_ffi)
- [API Documentation](https://pub.dev/documentation/battery_ffi/latest/)
