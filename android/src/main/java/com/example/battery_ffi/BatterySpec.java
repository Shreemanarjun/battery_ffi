package com.example.battery_ffi;

import com.example.battery_ffi.BatteryState;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Build;
import android.os.IBinder;
import android.os.PowerManager;

import androidx.annotation.Keep;
import androidx.core.app.NotificationCompat;

import java.util.ArrayList;
import java.util.List;

@Keep
public class BatterySpec {

    private static Context context;
    private static List<BatteryStateCallback> callbacks = new ArrayList<>();
    private static BatteryBroadcastReceiver batteryReceiver;
    private static boolean isRegistered = false;
    private static PowerManager.WakeLock wakeLock;
    private static boolean wakeLockAcquired = false;

    public BatterySpec() {
        // Context will be set later via setContext method
        this.context = null;
    }

    // Keep the old constructor for backward compatibility
    public BatterySpec(Context context) {
        this.context = context;
    }

    // Method to set context from Dart side
    public void setContext(Context context) {
        // If context is changing, unregister the old receiver first
        if (this.context != null && isRegistered) {
            try {
                this.context.unregisterReceiver(batteryReceiver);
            } catch (IllegalArgumentException e) {
                // Receiver might already be unregistered, ignore
            }
            isRegistered = false;
        }

        this.context = context;

        // Register the receiver immediately when context is set
        if (context != null && !isRegistered) {
            batteryReceiver = new BatteryBroadcastReceiver();
            IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
            context.registerReceiver(batteryReceiver, filter);
            isRegistered = true;
        }
    }

    public int getBatteryLevel() {
        if (context == null) return -1;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return -1;

        int level = batteryStatus.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
        int scale = batteryStatus.getIntExtra(BatteryManager.EXTRA_SCALE, -1);
        return (level * 100) / scale;
    }

    public BatteryState getBatteryState() {
        if (context == null) return BatteryState.unknown;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return BatteryState.unknown;

        int status = batteryStatus.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
        if (status == BatteryManager.BATTERY_STATUS_CHARGING) {
            return BatteryState.charging;
        } else if (status == BatteryManager.BATTERY_STATUS_DISCHARGING) {
            return BatteryState.discharging;
        } else if (status == BatteryManager.BATTERY_STATUS_NOT_CHARGING) {
            return BatteryState.notCharging;
        } else if (status == BatteryManager.BATTERY_STATUS_FULL) {
            return BatteryState.full;
        } else {
            return BatteryState.unknown;
        }
    }

    public Boolean isInBatterySaveMode() {
        if (context == null) return false;

        PowerManager powerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
        if (powerManager != null) {
            return powerManager.isPowerSaveMode();
        }
        return false;
    }

    public BatteryHealth getBatteryHealth() {
        if (context == null) return BatteryHealth.unknown;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return BatteryHealth.unknown;

        int health = batteryStatus.getIntExtra(BatteryManager.EXTRA_HEALTH, -1);
        switch (health) {
            case BatteryManager.BATTERY_HEALTH_GOOD:
                return BatteryHealth.good;
            case BatteryManager.BATTERY_HEALTH_OVERHEAT:
                return BatteryHealth.overheat;
            case BatteryManager.BATTERY_HEALTH_DEAD:
                return BatteryHealth.dead;
            case BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE:
                return BatteryHealth.over_voltage;
            case BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE:
                return BatteryHealth.unspecified_failure;
            case BatteryManager.BATTERY_HEALTH_COLD:
                return BatteryHealth.cold;
            default:
                return BatteryHealth.unknown;
        }
    }

    public Boolean isChargerConnected() {
        if (context == null) return false;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return false;

        int plugged = batteryStatus.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
        return plugged == BatteryManager.BATTERY_PLUGGED_AC ||
               plugged == BatteryManager.BATTERY_PLUGGED_USB ||
               plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS;
    }

    public int getBatteryTemperature() {
        if (context == null) return -1;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return -1;

        // Temperature is in tenths of a degree Celsius
        return batteryStatus.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1);
    }

    public int getBatteryVoltage() {
        if (context == null) return -1;

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return -1;

        // Voltage is in millivolts
        return batteryStatus.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1);
    }

    public int getMaxChargingCurrent() {
        if (context == null) return -1;

        // Try to get charging current from BatteryManager
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            // This API is available on API level 21+
            try {
                int current = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                // Some devices return negative values for discharge current
                // Positive values indicate charging current
                return Math.abs(current);
            } catch (Exception e) {
                // Fallback: try to estimate based on charging status
                try {
                    IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
                    Intent batteryStatus = context.registerReceiver(null, filter);
                    if (batteryStatus != null) {
                        int status = batteryStatus.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
                        if (status == BatteryManager.BATTERY_STATUS_CHARGING) {
                            // Estimate typical charging current for common chargers
                            // AC charger: ~1000-2000mA, USB: ~500-1000mA
                            int plugged = batteryStatus.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
                            if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                                return 1500; // Estimate for AC charging
                            } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                                return 500; // Estimate for USB charging
                            } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                                return 1000; // Estimate for wireless charging
                            }
                        }
                    }
                } catch (Exception e2) {
                    // All fallbacks failed
                }
                return -1;
            }
        }
        return -1;
    }

    public int getBatteryCapacity() {
        if (context == null) return -1;

        // Try to get battery capacity from BatteryManager
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            // This API is available on API level 21+
            try {
                return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER);
            } catch (Exception e) {
                // Fallback if API is not available
                return -1;
            }
        }
        return -1;
    }

    public int getChargingSpeed() {
        if (context == null) return -1;

        // Calculate charging speed based on current and voltage
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            try {
                int current = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                int voltage = getBatteryVoltage();

                if (Math.abs(current) > 0 && voltage > 0) {
                    // Power in watts = current (mA) * voltage (mV) / 1,000,000
                    // Use absolute value as some devices return negative for discharge
                    return (Math.abs(current) * voltage) / 1000000;
                }
            } catch (Exception e) {
                // Fallback: estimate based on charging type
                try {
                    IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
                    Intent batteryStatus = context.registerReceiver(null, filter);
                    if (batteryStatus != null) {
                        int status = batteryStatus.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
                        if (status == BatteryManager.BATTERY_STATUS_CHARGING) {
                            int plugged = batteryStatus.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
                            int voltage = batteryStatus.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1);

                            if (voltage > 0) {
                                // Estimate power based on charger type and voltage
                                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                                    // AC charger: ~1500mA * voltage / 1,000,000
                                    return (1500 * voltage) / 1000000;
                                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                                    // USB charger: ~500mA * voltage / 1,000,000
                                    return (500 * voltage) / 1000000;
                                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                                    // Wireless charger: ~1000mA * voltage / 1,000,000
                                    return (1000 * voltage) / 1000000;
                                }
                            } else {
                                // Fallback estimates without voltage
                                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                                    return 10; // ~10W typical AC charging
                                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                                    return 3; // ~3W typical USB charging
                                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                                    return 5; // ~5W typical wireless charging
                                }
                            }
                        }
                    }
                } catch (Exception e2) {
                    // All fallbacks failed
                }
                return -1;
            }
        }
        return -1;
    }

    public String getChargingType() {
        if (context == null) return "unknown";

        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        Intent batteryStatus = context.registerReceiver(null, filter);

        if (batteryStatus == null) return "unknown";

        int plugged = batteryStatus.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
        switch (plugged) {
            case BatteryManager.BATTERY_PLUGGED_AC:
                return "AC";
            case BatteryManager.BATTERY_PLUGGED_USB:
                return "USB";
            case BatteryManager.BATTERY_PLUGGED_WIRELESS:
                return "Wireless";
            default:
                return "None";
        }
    }

    public boolean isChargingCurrentFromApi() {
        if (context == null) return false;

        // Check if we can get real current from BatteryManager
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            try {
                int current = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                return Math.abs(current) > 0; // Return true if we got a valid current reading
            } catch (Exception e) {
                // API not available or failed
            }
        }
        return false; // Using fallback estimation
    }

    public boolean isChargingSpeedFromApi() {
        if (context == null) return false;

        // Check if we can calculate real speed from current and voltage
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            try {
                int current = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                int voltage = getBatteryVoltage();
                return Math.abs(current) > 0 && voltage > 0; // Both current and voltage available
            } catch (Exception e) {
                // API not available or failed
            }
        }
        return false; // Using fallback estimation
    }

    public boolean isBatteryCapacityFromApi() {
        if (context == null) return false;

        // Check if we can get real capacity from BatteryManager
        BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
        if (batteryManager != null) {
            try {
                int capacity = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER);
                return capacity > 0; // Return true if we got a valid capacity reading
            } catch (Exception e) {
                // API not available or failed
            }
        }
        return false; // API not available
    }

    // Reset all static state (call this when app restarts)
    public static void reset() {
        // Clear all callbacks to prevent calling into stale Dart objects
        callbacks.clear();

        // Reset other state
        context = null;
        batteryReceiver = null;
        isRegistered = false;

        // Note: wakeLock is intentionally not reset here as it should persist
        // across app restarts for background monitoring
    }

    // Register a callback for battery state changes
    public static void registerBatteryCallback(BatteryStateCallback callback) {
        if (context == null) return;

        callbacks.add(callback);

        // Note: Receiver is now registered immediately when context is set
        // This ensures we get battery updates even when app is in background
    }

    // Unregister a callback for battery state changes
    public static void unregisterBatteryCallback(BatteryStateCallback callback) {
        callbacks.remove(callback);

        // Note: Receiver stays registered as long as context exists
        // This ensures continuous battery monitoring
    }

    // Acquire wake lock for continuous battery monitoring
    public static void acquireWakeLock() {
        if (context == null) return;

        try {
            if (wakeLock == null) {
                PowerManager powerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
                if (powerManager != null) {
                    // Use PARTIAL_WAKE_LOCK to keep CPU running but allow screen to turn off
                    wakeLock = powerManager.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "BatteryFFI:WakeLock");
                    wakeLock.setReferenceCounted(false);
                }
            }

            if (wakeLock != null && !wakeLock.isHeld()) {
                wakeLock.acquire();
                wakeLockAcquired = true;
            }
        } catch (Exception e) {
            // Wake lock acquisition failed, continue without it
        }
    }

    // Release wake lock
    public static void releaseWakeLock() {
        try {
            if (wakeLock != null && wakeLock.isHeld()) {
                wakeLock.release();
                wakeLockAcquired = false;
            }
        } catch (Exception e) {
            // Wake lock release failed, continue
        }
    }

    // Check if wake lock is currently held
    public static boolean isWakeLockHeld() {
        return wakeLockAcquired && wakeLock != null && wakeLock.isHeld();
    }

    // Get the list of registered callbacks (for service access)
    public static List<BatteryStateCallback> getCallbacks() {
        return new ArrayList<>(callbacks); // Return a copy to prevent external modification
    }

    // BroadcastReceiver to listen for battery state changes
    private static class BatteryBroadcastReceiver extends BroadcastReceiver {
        @Override
        public void onReceive(Context context, Intent intent) {
            // Null safety checks
            if (context == null || intent == null) {
                return;
            }

            if (!Intent.ACTION_BATTERY_CHANGED.equals(intent.getAction())) {
                return;
            }

            // Only process if we have active callbacks to avoid unnecessary work
            if (callbacks == null || callbacks.isEmpty()) {
                return;
            }

            // Get current battery state
            int status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
            int level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
            int scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1);
            int health = intent.getIntExtra(BatteryManager.EXTRA_HEALTH, -1);
            int plugged = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
            int temperature = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1);
            int voltage = intent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1);
            int batteryLevel = (level * 100) / scale;

            // Get max charging current with fallbacks
            int maxChargingCurrent = -1;
            int batteryCapacity = -1;
            int chargingSpeed = -1;
            BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
            if (batteryManager != null) {
                try {
                    maxChargingCurrent = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                    // Use absolute value as some devices return negative for discharge
                    maxChargingCurrent = Math.abs(maxChargingCurrent);

                    batteryCapacity = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER);

                    // Calculate charging speed (power in watts)
                    if (maxChargingCurrent > 0 && voltage > 0) {
                        chargingSpeed = (maxChargingCurrent * voltage) / 1000000;
                    }
                } catch (Exception e) {
                    maxChargingCurrent = -1;
                    batteryCapacity = -1;
                    chargingSpeed = -1;
                }
            }

            // Fallback for charging current if API failed
            if (maxChargingCurrent <= 0 && status == BatteryManager.BATTERY_STATUS_CHARGING) {
                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                    maxChargingCurrent = 1500; // Estimate for AC charging
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                    maxChargingCurrent = 500; // Estimate for USB charging
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                    maxChargingCurrent = 1000; // Estimate for wireless charging
                }
            }

            // Fallback for charging speed if calculation failed
            if (chargingSpeed <= 0 && status == BatteryManager.BATTERY_STATUS_CHARGING && voltage > 0) {
                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                    chargingSpeed = (1500 * voltage) / 1000000;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                    chargingSpeed = (500 * voltage) / 1000000;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                    chargingSpeed = (1000 * voltage) / 1000000;
                }
            } else if (chargingSpeed <= 0 && status == BatteryManager.BATTERY_STATUS_CHARGING) {
                // Fallback without voltage
                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                    chargingSpeed = 10; // ~10W typical AC charging
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                    chargingSpeed = 3; // ~3W typical USB charging
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                    chargingSpeed = 5; // ~5W typical wireless charging
                }
            }

            // Get charging type
            String chargingType;
            switch (plugged) {
                case BatteryManager.BATTERY_PLUGGED_AC:
                    chargingType = "AC";
                    break;
                case BatteryManager.BATTERY_PLUGGED_USB:
                    chargingType = "USB";
                    break;
                case BatteryManager.BATTERY_PLUGGED_WIRELESS:
                    chargingType = "Wireless";
                    break;
                default:
                    chargingType = "None";
                    break;
            }

            BatteryState batteryState;
            switch (status) {
                case BatteryManager.BATTERY_STATUS_CHARGING:
                    batteryState = BatteryState.charging;
                    break;
                case BatteryManager.BATTERY_STATUS_DISCHARGING:
                    batteryState = BatteryState.discharging;
                    break;
                case BatteryManager.BATTERY_STATUS_NOT_CHARGING:
                    batteryState = BatteryState.notCharging;
                    break;
                case BatteryManager.BATTERY_STATUS_FULL:
                    batteryState = BatteryState.full;
                    break;
                default:
                    batteryState = BatteryState.unknown;
                    break;
            }

            // Get battery health
            BatteryHealth batteryHealth;
            switch (health) {
                case BatteryManager.BATTERY_HEALTH_GOOD:
                    batteryHealth = BatteryHealth.good;
                    break;
                case BatteryManager.BATTERY_HEALTH_OVERHEAT:
                    batteryHealth = BatteryHealth.overheat;
                    break;
                case BatteryManager.BATTERY_HEALTH_DEAD:
                    batteryHealth = BatteryHealth.dead;
                    break;
                case BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE:
                    batteryHealth = BatteryHealth.over_voltage;
                    break;
                case BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE:
                    batteryHealth = BatteryHealth.unspecified_failure;
                    break;
                case BatteryManager.BATTERY_HEALTH_COLD:
                    batteryHealth = BatteryHealth.cold;
                    break;
                default:
                    batteryHealth = BatteryHealth.unknown;
                    break;
            }

            // Check if charger is connected
            boolean isChargerConnected = plugged == BatteryManager.BATTERY_PLUGGED_AC ||
                                       plugged == BatteryManager.BATTERY_PLUGGED_USB ||
                                       plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS;

            // Get battery saver mode
            boolean isBatterySaverMode = false;
            PowerManager powerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
            if (powerManager != null) {
                isBatterySaverMode = powerManager.isPowerSaveMode();
            }

            // Notify all registered callbacks
            for (BatteryStateCallback callback : callbacks) {
                try {
                    callback.onBatteryStateChanged(batteryState, batteryLevel, isBatterySaverMode, batteryHealth, isChargerConnected, temperature, voltage, maxChargingCurrent, batteryCapacity, chargingSpeed, chargingType);
                } catch (Exception e) {
                    // Continue with other callbacks even if one fails
                }
            }
        }
    }
}
