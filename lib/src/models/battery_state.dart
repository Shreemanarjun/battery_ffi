/// Represents the current charging state of the battery.
///
/// This enum provides standardized values for battery charging states
/// across different platforms and APIs.
/// Represents the current charging state of the battery.
///
/// This enum provides standardized values for battery charging states
/// across different platforms and APIs.
enum BatteryState {
  /// Battery is currently charging
  charging,

  /// Battery is discharging (normal usage)
  discharging,

  /// Battery is not charging (plugged in but not charging)
  notCharging,

  /// Battery is fully charged
  full,

  /// Battery state is unknown or unavailable
  unknown;

  /// Create a BatteryState from a string representation.
  ///
  /// This is useful for converting platform-specific string values
  /// to the standardized enum values.
  static BatteryState fromString(String? value) {
    if (value == null) return BatteryState.unknown;

    switch (value.toLowerCase()) {
      case 'charging':
        return BatteryState.charging;
      case 'discharging':
        return BatteryState.discharging;
      case 'not_charging':
      case 'notcharging':
        return BatteryState.notCharging;
      case 'full':
        return BatteryState.full;
      default:
        return BatteryState.unknown;
    }
  }

  /// Get a human-readable string representation of the battery state.
  String get displayName {
    switch (this) {
      case BatteryState.charging:
        return 'Charging';
      case BatteryState.discharging:
        return 'Discharging';
      case BatteryState.notCharging:
        return 'Not Charging';
      case BatteryState.full:
        return 'Full';
      case BatteryState.unknown:
        return 'Unknown';
    }
  }

  /// Get an icon name suitable for displaying the battery state.
  String get iconName {
    switch (this) {
      case BatteryState.charging:
        return 'battery_charging_full';
      case BatteryState.discharging:
        return 'battery_std';
      case BatteryState.notCharging:
        return 'battery_alert';
      case BatteryState.full:
        return 'battery_full';
      case BatteryState.unknown:
        return 'battery_unknown';
    }
  }
}
