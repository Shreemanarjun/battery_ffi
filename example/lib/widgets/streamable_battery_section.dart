import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:battery_ffi/android/battery_info_android_wrapper.dart';
import 'package:battery_ffi/android/kotlin_bindings.g.dart';

class StreamableBatterySection extends StatefulWidget {
  final BatteryInfoAndroidWrapper battery;

  const StreamableBatterySection({super.key, required this.battery});

  @override
  State<StreamableBatterySection> createState() =>
      _StreamableBatterySectionState();
}

class _StreamableBatterySectionState extends State<StreamableBatterySection> {
  // Stream subscriptions - need to be cancelled on dispose
  StreamSubscription<BatteryState>? _batteryStateSubscription;
  StreamSubscription<bool>? _batterySaverSubscription;
  StreamSubscription<BatteryHealth>? _batteryHealthSubscription;
  StreamSubscription<bool>? _chargerConnectionSubscription;

  // Throttling for stream updates
  DateTime? _lastBatteryStateUpdate;
  DateTime? _lastBatterySaverUpdate;
  DateTime? _lastBatteryHealthUpdate;
  DateTime? _lastChargerConnectionUpdate;

  // Current values
  BatteryState? _currentBatteryState;
  BatteryHealth? _currentBatteryHealth;
  bool _isBatterySaverMode = false;
  bool _isChargerConnected = false;
  int _batteryLevel = 0;

  @override
  void initState() {
    super.initState();
    _initializeStreams();
  }

  void _initializeStreams() {
    // Get initial values
    setState(() {
      _batteryLevel = widget.battery.batteryLevel;
      _currentBatteryState = widget.battery.batteryState;
      _currentBatteryHealth = widget.battery.batteryHealth;
      _isChargerConnected = widget.battery.isChargerConnected;
    });

    // Initialize battery saver mode
    widget.battery.isInBatterySaveMode.then((value) {
      if (mounted) {
        setState(() {
          _isBatterySaverMode = value;
        });
      }
    });

    // Set up stream subscriptions with throttling
    _batteryStateSubscription = widget.battery.onBatteryStateChanged.listen((
      BatteryState state,
    ) {
      _throttledUpdate(
        () {
          if (mounted) {
            setState(() {
              _currentBatteryState = state;
              _batteryLevel = widget.battery.batteryLevel;
            });
          }
        },
        _lastBatteryStateUpdate,
        200,
      ); // 200ms throttle
    });

    _batterySaverSubscription = widget.battery.onBatterySaverModeChanged.listen(
      (bool isEnabled) {
        _throttledUpdate(
          () {
            if (mounted) {
              setState(() {
                _isBatterySaverMode = isEnabled;
              });
            }
          },
          _lastBatterySaverUpdate,
          500,
        ); // 500ms throttle
      },
    );

    _batteryHealthSubscription = widget.battery.onBatteryHealthChanged.listen((
      BatteryHealth health,
    ) {
      _throttledUpdate(
        () {
          if (mounted) {
            setState(() {
              _currentBatteryHealth = health;
            });
          }
        },
        _lastBatteryHealthUpdate,
        1000,
      ); // 1s throttle (health changes less frequently)
    });

    _chargerConnectionSubscription = widget.battery.onChargerConnectionChanged
        .listen((bool isConnected) {
          _throttledUpdate(
            () {
              if (mounted) {
                setState(() {
                  _isChargerConnected = isConnected;
                });
              }
            },
            _lastChargerConnectionUpdate,
            300,
          ); // 300ms throttle
        });
  }

  // Throttled update method to prevent excessive UI updates
  void _throttledUpdate(
    VoidCallback update,
    DateTime? lastUpdate,
    int throttleMs,
  ) {
    final now = DateTime.now();
    if (lastUpdate == null ||
        now.difference(lastUpdate).inMilliseconds >= throttleMs) {
      update();
      // Update the corresponding last update time
      if (identical(lastUpdate, _lastBatteryStateUpdate)) {
        _lastBatteryStateUpdate = now;
      } else if (identical(lastUpdate, _lastBatterySaverUpdate)) {
        _lastBatterySaverUpdate = now;
      } else if (identical(lastUpdate, _lastBatteryHealthUpdate)) {
        _lastBatteryHealthUpdate = now;
      } else if (identical(lastUpdate, _lastChargerConnectionUpdate)) {
        _lastChargerConnectionUpdate = now;
      }
    }
  }

  @override
  void dispose() {
    // Cancel all stream subscriptions to prevent memory leaks
    _batteryStateSubscription?.cancel();
    _batterySaverSubscription?.cancel();
    _batteryHealthSubscription?.cancel();
    _chargerConnectionSubscription?.cancel();

    super.dispose();
  }

  Color _getBatteryColor() {
    if (_batteryLevel <= 20) return Colors.red;
    if (_batteryLevel <= 50) return Colors.orange;
    return Colors.green;
  }

  IconData _getBatteryIcon() {
    if (_currentBatteryState == BatteryState.charging) {
      return Icons.battery_charging_full;
    }
    if (_batteryLevel <= 20) return Icons.battery_1_bar;
    if (_batteryLevel <= 50) return Icons.battery_3_bar;
    if (_batteryLevel <= 80) return Icons.battery_5_bar;
    return Icons.battery_full;
  }

  String _getBatteryStateText() {
    if (_currentBatteryState == null) return 'Unknown';
    if (_currentBatteryState == BatteryState.charging) return 'Charging';
    if (_currentBatteryState == BatteryState.discharging) return 'Discharging';
    if (_currentBatteryState == BatteryState.notCharging) return 'Not Charging';
    if (_currentBatteryState == BatteryState.full) return 'Full';
    return 'Unknown';
  }

  IconData _getBatteryHealthIcon() {
    if (_currentBatteryHealth == null) return Icons.help_outline;
    if (_currentBatteryHealth == BatteryHealth.good) return Icons.check_circle;
    if (_currentBatteryHealth == BatteryHealth.overheat)
      return Icons.thermostat;
    if (_currentBatteryHealth == BatteryHealth.dead) return Icons.battery_alert;
    if (_currentBatteryHealth == BatteryHealth.over_voltage)
      return Icons.flash_on;
    if (_currentBatteryHealth == BatteryHealth.unspecified_failure)
      return Icons.error;
    if (_currentBatteryHealth == BatteryHealth.cold) return Icons.ac_unit;
    return Icons.help_outline;
  }

  Color _getBatteryHealthColor() {
    if (_currentBatteryHealth == null) return Colors.grey;
    if (_currentBatteryHealth == BatteryHealth.good) return Colors.green;
    if (_currentBatteryHealth == BatteryHealth.overheat) return Colors.red;
    if (_currentBatteryHealth == BatteryHealth.dead) return Colors.red;
    if (_currentBatteryHealth == BatteryHealth.over_voltage)
      return Colors.orange;
    if (_currentBatteryHealth == BatteryHealth.unspecified_failure)
      return Colors.red;
    if (_currentBatteryHealth == BatteryHealth.cold) return Colors.blue;
    return Colors.grey;
  }

  String _getBatteryHealthText() {
    if (_currentBatteryHealth == null) return 'Unknown';
    if (_currentBatteryHealth == BatteryHealth.good) return 'Good';
    if (_currentBatteryHealth == BatteryHealth.overheat) return 'Overheat';
    if (_currentBatteryHealth == BatteryHealth.dead) return 'Dead';
    if (_currentBatteryHealth == BatteryHealth.over_voltage)
      return 'Over Voltage';
    if (_currentBatteryHealth == BatteryHealth.unspecified_failure)
      return 'Failure';
    if (_currentBatteryHealth == BatteryHealth.cold) return 'Cold';
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Battery Level Card (Streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(_getBatteryIcon(), color: _getBatteryColor()),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Level (Stream)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '$_batteryLevel%',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _getBatteryColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Battery State Card (Streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _currentBatteryState == BatteryState.charging
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color: _currentBatteryState == BatteryState.charging
                      ? Colors.green
                      : Colors.grey,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery State (Stream)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _getBatteryStateText(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Battery Saver Mode Card (Streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _isBatterySaverMode
                      ? Icons.power_settings_new
                      : Icons.power_off,
                  color: _isBatterySaverMode ? Colors.orange : Colors.grey,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Saver Mode (Stream)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _isBatterySaverMode ? 'Enabled' : 'Disabled',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _isBatterySaverMode
                              ? Colors.orange
                              : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Battery Health Card (Streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(_getBatteryHealthIcon(), color: _getBatteryHealthColor()),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Health (Stream)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _getBatteryHealthText(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _getBatteryHealthColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Charger Connection Card (Streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _isChargerConnected ? Icons.power : Icons.power_off,
                  color: _isChargerConnected ? Colors.blue : Colors.grey,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charger Connection (Stream)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _isChargerConnected ? 'Connected' : 'Disconnected',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _isChargerConnected
                              ? Colors.blue
                              : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
