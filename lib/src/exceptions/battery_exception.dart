/// Exception thrown when battery monitoring operations fail.
///
/// This exception provides detailed information about battery-related errors,
/// including the type of error, platform-specific details, and recovery suggestions.
class BatteryException implements Exception {
  /// The error message describing what went wrong.
  final String message;

  /// The type of battery error that occurred.
  final BatteryErrorType type;

  /// Platform-specific error code (if available).
  final String? errorCode;

  /// Additional details about the error (platform-specific).
  final dynamic details;

  /// Suggested recovery action for the user.
  final String? recoverySuggestion;

  /// Create a new BatteryException.
  const BatteryException(
    this.message, {
    this.type = BatteryErrorType.unknown,
    this.errorCode,
    this.details,
    this.recoverySuggestion,
  });

  @override
  String toString() {
    final buffer = StringBuffer('BatteryException: $message');

    if (errorCode != null) {
      buffer.write(' (Error code: $errorCode)');
    }

    if (recoverySuggestion != null) {
      buffer.write('\nRecovery suggestion: $recoverySuggestion');
    }

    return buffer.toString();
  }

  /// Create a BatteryException for unsupported platform.
  factory BatteryException.unsupportedPlatform(String platform) {
    return BatteryException(
      'Battery monitoring is not supported on platform: $platform',
      type: BatteryErrorType.unsupportedPlatform,
      recoverySuggestion:
          'This package requires a mobile or desktop platform with battery APIs.',
    );
  }

  /// Create a BatteryException for permission denied.
  factory BatteryException.permissionDenied(String permission) {
    return BatteryException(
      'Battery permission denied: $permission',
      type: BatteryErrorType.permissionDenied,
      recoverySuggestion:
          'Grant battery permissions in app settings and restart the app.',
    );
  }

  /// Create a BatteryException for JNI errors.
  factory BatteryException.jniError(String details) {
    return BatteryException(
      'JNI communication error: $details',
      type: BatteryErrorType.jniError,
      details: details,
      recoverySuggestion:
          'Try restarting the app. If the problem persists, the device may have compatibility issues.',
    );
  }

  /// Create a BatteryException for initialization failure.
  factory BatteryException.initializationFailed(String reason) {
    return BatteryException(
      'Battery monitor initialization failed: $reason',
      type: BatteryErrorType.initializationFailed,
      details: reason,
      recoverySuggestion:
          'Ensure the device has battery monitoring capabilities and try again.',
    );
  }

  /// Create a BatteryException for API unavailability.
  factory BatteryException.apiUnavailable(String apiName) {
    return BatteryException(
      'Battery API unavailable: $apiName',
      type: BatteryErrorType.apiUnavailable,
      recoverySuggestion:
          'This feature may not be available on your device or Android version.',
    );
  }
}

/// Types of battery-related errors that can occur.
enum BatteryErrorType {
  /// Unknown or unspecified error
  unknown,

  /// Battery monitoring is not supported on this platform
  unsupportedPlatform,

  /// Required permissions were denied
  permissionDenied,

  /// JNI communication failed
  jniError,

  /// Battery monitor initialization failed
  initializationFailed,

  /// Requested battery API is not available
  apiUnavailable,

  /// Battery service is not available
  serviceUnavailable,

  /// Timeout occurred during battery operation
  timeout,

  /// Invalid parameters provided
  invalidParameter;

  /// Get a human-readable description of the error type.
  String get description {
    switch (this) {
      case BatteryErrorType.unknown:
        return 'Unknown error';
      case BatteryErrorType.unsupportedPlatform:
        return 'Unsupported platform';
      case BatteryErrorType.permissionDenied:
        return 'Permission denied';
      case BatteryErrorType.jniError:
        return 'JNI communication error';
      case BatteryErrorType.initializationFailed:
        return 'Initialization failed';
      case BatteryErrorType.apiUnavailable:
        return 'API unavailable';
      case BatteryErrorType.serviceUnavailable:
        return 'Service unavailable';
      case BatteryErrorType.timeout:
        return 'Operation timeout';
      case BatteryErrorType.invalidParameter:
        return 'Invalid parameter';
    }
  }
}
