/// Represents the type of charger currently connected to the device.
///
/// This enum provides standardized values for different charging connection types
/// across various platforms and charging standards.
enum ChargingType {
  /// AC power adapter (wall charger)
  ac,

  /// USB connection (computer, portable charger, etc.)
  usb,

  /// Wireless charging
  wireless,

  /// No charger connected
  none,

  /// Charging type is unknown or unavailable
  unknown;

  /// Create a ChargingType from a string representation.
  ///
  /// This is useful for converting platform-specific string values
  /// to the standardized enum values.
  static ChargingType fromString(String? value) {
    if (value == null || value.isEmpty) return ChargingType.none;

    switch (value.toLowerCase()) {
      case 'ac':
      case 'mains':
      case 'wall':
        return ChargingType.ac;
      case 'usb':
        return ChargingType.usb;
      case 'wireless':
      case 'inductive':
        return ChargingType.wireless;
      case 'none':
      case 'disconnected':
        return ChargingType.none;
      default:
        return ChargingType.unknown;
    }
  }

  /// Get a human-readable string representation of the charging type.
  String get displayName {
    switch (this) {
      case ChargingType.ac:
        return 'AC';
      case ChargingType.usb:
        return 'USB';
      case ChargingType.wireless:
        return 'Wireless';
      case ChargingType.none:
        return 'None';
      case ChargingType.unknown:
        return 'Unknown';
    }
  }

  /// Get an icon name suitable for displaying the charging type.
  String get iconName {
    switch (this) {
      case ChargingType.ac:
        return 'power';
      case ChargingType.usb:
        return 'usb';
      case ChargingType.wireless:
        return 'wifi';
      case ChargingType.none:
        return 'power_off';
      case ChargingType.unknown:
        return 'help_outline';
    }
  }

  /// Whether the device is currently connected to a charger.
  bool get isCharging {
    return this != ChargingType.none && this != ChargingType.unknown;
  }

  /// Get the typical charging speed category for this charging type.
  ChargingSpeed get typicalSpeed {
    switch (this) {
      case ChargingType.ac:
        return ChargingSpeed.fast;
      case ChargingType.usb:
        return ChargingSpeed.slow;
      case ChargingType.wireless:
        return ChargingSpeed.medium;
      case ChargingType.none:
      case ChargingType.unknown:
        return ChargingSpeed.none;
    }
  }
}

/// Represents the typical charging speed for different charging methods.
enum ChargingSpeed {
  /// No charging
  none,

  /// Slow charging (typically USB 2.0, ~5W)
  slow,

  /// Medium charging (typically USB 3.0 or wireless, ~10-15W)
  medium,

  /// Fast charging (typically AC adapter, >15W)
  fast;

  /// Get a human-readable string representation.
  String get displayName {
    switch (this) {
      case ChargingSpeed.none:
        return 'None';
      case ChargingSpeed.slow:
        return 'Slow';
      case ChargingSpeed.medium:
        return 'Medium';
      case ChargingSpeed.fast:
        return 'Fast';
    }
  }

  /// Get the typical wattage range for this speed category.
  String get wattageRange {
    switch (this) {
      case ChargingSpeed.none:
        return '0W';
      case ChargingSpeed.slow:
        return '5-10W';
      case ChargingSpeed.medium:
        return '10-20W';
      case ChargingSpeed.fast:
        return '20W+';
    }
  }
}
