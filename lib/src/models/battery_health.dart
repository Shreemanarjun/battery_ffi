/// Represents the health status of the battery.
///
/// This enum provides standardized values for battery health states
/// across different platforms and APIs. Battery health indicates
/// the overall condition and performance capability of the battery.
enum BatteryHealth {
  /// Battery is in good health and functioning normally
  good,

  /// Battery is overheating
  overheat,

  /// Battery is dead and needs replacement
  dead,

  /// Battery has over voltage issues
  overVoltage,

  /// Battery has unspecified failure
  unspecifiedFailure,

  /// Battery is cold (temperature too low)
  cold,

  /// Battery health status is unknown or unavailable
  unknown;

  /// Create a BatteryHealth from a string representation.
  ///
  /// This is useful for converting platform-specific string values
  /// to the standardized enum values.
  static BatteryHealth fromString(String? value) {
    if (value == null) return BatteryHealth.unknown;

    switch (value.toLowerCase()) {
      case 'good':
      case 'healthy':
        return BatteryHealth.good;
      case 'overheat':
      case 'over_heat':
        return BatteryHealth.overheat;
      case 'dead':
        return BatteryHealth.dead;
      case 'over_voltage':
      case 'overvoltage':
        return BatteryHealth.overVoltage;
      case 'unspecified_failure':
      case 'failure':
        return BatteryHealth.unspecifiedFailure;
      case 'cold':
        return BatteryHealth.cold;
      case 'unknown':
        return BatteryHealth.unknown;
      default:
        // Handle any other unknown values
        return BatteryHealth.unknown;
    }
  }

  /// Get a human-readable string representation of the battery health.
  String get displayName {
    switch (this) {
      case BatteryHealth.good:
        return 'Good';
      case BatteryHealth.overheat:
        return 'Overheat';
      case BatteryHealth.dead:
        return 'Dead';
      case BatteryHealth.overVoltage:
        return 'Over Voltage';
      case BatteryHealth.unspecifiedFailure:
        return 'Failure';
      case BatteryHealth.cold:
        return 'Cold';
      case BatteryHealth.unknown:
        return 'Unknown';
    }
  }

  /// Get an icon name suitable for displaying the battery health.
  String get iconName {
    switch (this) {
      case BatteryHealth.good:
        return 'check_circle';
      case BatteryHealth.overheat:
        return 'thermostat';
      case BatteryHealth.dead:
        return 'battery_alert';
      case BatteryHealth.overVoltage:
        return 'flash_on';
      case BatteryHealth.unspecifiedFailure:
        return 'error';
      case BatteryHealth.cold:
        return 'ac_unit';
      case BatteryHealth.unknown:
        return 'help_outline';
    }
  }

  /// Get a color suitable for displaying the battery health status.
  ///
  /// Returns a color name that can be used with Flutter's color system.
  String get colorName {
    switch (this) {
      case BatteryHealth.good:
        return 'green';
      case BatteryHealth.overheat:
      case BatteryHealth.dead:
      case BatteryHealth.unspecifiedFailure:
        return 'red';
      case BatteryHealth.overVoltage:
        return 'orange';
      case BatteryHealth.cold:
        return 'blue';
      case BatteryHealth.unknown:
        return 'grey';
    }
  }

  /// Whether this health status indicates a problem that needs attention.
  bool get isProblematic {
    return this != BatteryHealth.good && this != BatteryHealth.unknown;
  }
}
