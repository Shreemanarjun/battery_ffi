import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:battery_ffi/android/battery_info_android_wrapper.dart';

class NonStreamableBatterySection extends StatefulWidget {
  final BatteryInfoAndroidWrapper battery;

  const NonStreamableBatterySection({super.key, required this.battery});

  @override
  State<NonStreamableBatterySection> createState() =>
      _NonStreamableBatterySectionState();
}

class _NonStreamableBatterySectionState
    extends State<NonStreamableBatterySection> {
  // Current synchronous values
  int _batteryLevel = 0;
  double _batteryTemperature = 0.0;
  double _batteryVoltage = 0.0;
  int _maxChargingCurrent = 0;
  int _batteryCapacity = 0;
  int _chargingSpeed = 0;
  String _chargingType = 'None';
  bool _isBatterySaverMode = false;

  // Rate limiting
  bool _isRefreshing = false;
  DateTime? _lastRefreshTime;

  @override
  void initState() {
    super.initState();
    _updateValues();
  }

  Future<void> _updateValues() async {
    // Prevent rapid successive refreshes (minimum 500ms apart)
    final now = DateTime.now();
    if (_lastRefreshTime != null &&
        now.difference(_lastRefreshTime!).inMilliseconds < 500) {
      return;
    }

    // Prevent concurrent refreshes
    if (_isRefreshing) return;

    _isRefreshing = true;
    _lastRefreshTime = now;

    // Pause streams during refresh to prevent JNI overload
    BatteryInfoAndroidWrapper.pauseStreams();

    try {
      // Use async access to avoid blocking UI thread
      final batteryLevel = widget.battery.batteryLevel;
      final batteryTemperature = widget.battery.batteryTemperature;
      final batteryVoltage = widget.battery.batteryVoltage;
      final maxChargingCurrent = widget.battery.maxChargingCurrent;
      final batteryCapacity = widget.battery.batteryCapacity;
      final chargingSpeed = widget.battery.chargingSpeed;
      final chargingType = widget.battery.chargingType;

      if (mounted) {
        setState(() {
          _batteryLevel = batteryLevel;
          _batteryTemperature = batteryTemperature;
          _batteryVoltage = batteryVoltage;
          _maxChargingCurrent = maxChargingCurrent;
          _batteryCapacity = batteryCapacity;
          _chargingSpeed = chargingSpeed;
          _chargingType = chargingType;
        });
      }

      // Update battery saver mode asynchronously
      final isBatterySaverMode = await widget.battery.isInBatterySaveMode;
      if (mounted) {
        setState(() {
          _isBatterySaverMode = isBatterySaverMode;
        });
      }
    } catch (e) {
      // Handle any errors during refresh
      debugPrint('Error refreshing battery data: $e');
    } finally {
      _isRefreshing = false;
      // Resume streams after a short delay to allow UI to settle
      Future.delayed(const Duration(milliseconds: 100), () {
        BatteryInfoAndroidWrapper.resumeStreams();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Refresh Button with debouncing
        ShadButton(
          onPressed: _isRefreshing ? null : _updateValues,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isRefreshing)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(Icons.refresh),
              const SizedBox(width: 8),
              Text(_isRefreshing ? 'Refreshing...' : 'Refresh Current Values'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Battery Level Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.battery_std, color: _getBatteryColor()),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Level (Sync)',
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

        // Battery Temperature Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.thermostat,
                  color: _batteryTemperature > 40 ? Colors.red : Colors.orange,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Temperature (Sync)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${_batteryTemperature.toStringAsFixed(1)}°C',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _batteryTemperature > 40
                              ? Colors.red
                              : Colors.orange,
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

        // Battery Voltage Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.flash_on, color: Colors.purple),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Battery Voltage (Sync)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${_batteryVoltage.toStringAsFixed(2)}V',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.purple,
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

        // Max Charging Current Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.bolt, color: Colors.amber),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Max Charging Current (Sync)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: widget.battery.isChargingCurrentFromApi
                                  ? Colors.green
                                  : Colors.orange,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.battery.isChargingCurrentFromApi
                                  ? 'API'
                                  : 'EST',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _maxChargingCurrent > 0
                            ? '${_maxChargingCurrent}mA'
                            : 'N/A',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.amber,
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

        // Battery Capacity Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.battery_std, color: Colors.teal),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Battery Capacity (Sync)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: widget.battery.isBatteryCapacityFromApi
                                  ? Colors.green
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.battery.isBatteryCapacityFromApi
                                  ? 'API'
                                  : 'N/A',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _batteryCapacity > 0
                            ? '${(_batteryCapacity / 1000).toStringAsFixed(0)}mAh'
                            : 'N/A',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.teal,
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

        // Charging Speed Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.speed,
                  color: _chargingSpeed > 10 ? Colors.green : Colors.blue,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Charging Speed (Sync)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: widget.battery.isChargingSpeedFromApi
                                  ? Colors.green
                                  : Colors.orange,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.battery.isChargingSpeedFromApi
                                  ? 'API'
                                  : 'EST',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _chargingSpeed > 0 ? '${_chargingSpeed}W' : 'N/A',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _chargingSpeed > 10
                              ? Colors.green
                              : Colors.blue,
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

        // Charging Type Card (Non-streamable)
        ShadCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _chargingType == 'AC'
                      ? Icons.power
                      : _chargingType == 'USB'
                      ? Icons.usb
                      : _chargingType == 'Wireless'
                      ? Icons.wifi
                      : Icons.power_off,
                  color: _chargingType != 'None' ? Colors.indigo : Colors.grey,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charging Type (Sync)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _chargingType,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _chargingType != 'None'
                              ? Colors.indigo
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

        // Battery Saver Mode Card (Non-streamable)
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
                        'Battery Saver Mode (Sync)',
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
      ],
    );
  }

  Color _getBatteryColor() {
    if (_batteryLevel <= 20) return Colors.red;
    if (_batteryLevel <= 50) return Colors.orange;
    return Colors.green;
  }
}
