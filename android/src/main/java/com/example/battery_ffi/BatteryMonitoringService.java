package com.example.battery_ffi;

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
public class BatteryMonitoringService extends Service {

    private static final String CHANNEL_ID = "BatteryMonitoringChannel";
    private static final int NOTIFICATION_ID = 1001;

    private BatteryBroadcastReceiver batteryReceiver;
    private PowerManager.WakeLock wakeLock;
    private boolean wakeLockAcquired = false;

    @Override
    public void onCreate() {
        super.onCreate();

        // Create notification channel for Android 8.0+
        createNotificationChannel();

        // Start foreground service with notification
        Notification notification = buildNotification();
        startForeground(NOTIFICATION_ID, notification);

        // Acquire wake lock to keep CPU running
        acquireWakeLock();

        // Register battery broadcast receiver
        batteryReceiver = new BatteryBroadcastReceiver();
        IntentFilter filter = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
        registerReceiver(batteryReceiver, filter);
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        // Return START_STICKY to ensure service restarts if killed
        return START_STICKY;
    }

    @Override
    public void onDestroy() {
        super.onDestroy();

        // Unregister receiver
        if (batteryReceiver != null) {
            try {
                unregisterReceiver(batteryReceiver);
            } catch (IllegalArgumentException e) {
                // Receiver might already be unregistered
            }
        }

        // Release wake lock
        releaseWakeLock();

        // Stop foreground service
        stopForeground(true);
        stopSelf();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null; // Not a bound service
    }

    private void createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel channel = new NotificationChannel(
                CHANNEL_ID,
                "Battery Monitoring",
                NotificationManager.IMPORTANCE_LOW
            );
            channel.setDescription("Continuous battery monitoring service");
            channel.setShowBadge(false); // Don't show badge on app icon

            NotificationManager notificationManager = getSystemService(NotificationManager.class);
            if (notificationManager != null) {
                notificationManager.createNotificationChannel(channel);
            }
        }
    }

    private Notification buildNotification() {
        Intent notificationIntent = new Intent(this, getMainActivityClass());
        PendingIntent pendingIntent = PendingIntent.getActivity(
            this,
            0,
            notificationIntent,
            PendingIntent.FLAG_IMMUTABLE
        );

        return new NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Battery Monitor Active")
            .setContentText("Continuous battery monitoring is running")
            .setSmallIcon(android.R.drawable.ic_lock_idle_charging) // Use system charging icon
            .setContentIntent(pendingIntent)
            .setOngoing(true) // Can't be dismissed by user
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .build();
    }

    private Class<?> getMainActivityClass() {
        try {
            // Try to find the main activity class
            return Class.forName(getPackageName() + ".MainActivity");
        } catch (ClassNotFoundException e) {
            // Fallback - return a generic intent
            return null;
        }
    }

    private void acquireWakeLock() {
        try {
            if (wakeLock == null) {
                PowerManager powerManager = (PowerManager) getSystemService(Context.POWER_SERVICE);
                if (powerManager != null) {
                    wakeLock = powerManager.newWakeLock(
                        PowerManager.PARTIAL_WAKE_LOCK,
                        "BatteryMonitoringService:WakeLock"
                    );
                    wakeLock.setReferenceCounted(false);
                }
            }

            if (wakeLock != null && !wakeLock.isHeld()) {
                wakeLock.acquire(10 * 60 * 1000L); // Acquire for 10 minutes, auto-renew
                wakeLockAcquired = true;
            }
        } catch (Exception e) {
            // Wake lock acquisition failed
        }
    }

    private void releaseWakeLock() {
        try {
            if (wakeLock != null && wakeLock.isHeld()) {
                wakeLock.release();
                wakeLockAcquired = false;
            }
        } catch (Exception e) {
            // Wake lock release failed
        }
    }

    // BroadcastReceiver for battery changes (same as in BatterySpec)
    private class BatteryBroadcastReceiver extends BroadcastReceiver {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (!Intent.ACTION_BATTERY_CHANGED.equals(intent.getAction())) {
                return;
            }

            // Get battery data and notify callbacks (same logic as BatterySpec)
            int status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
            int level = intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
            int scale = intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1);
            int health = intent.getIntExtra(BatteryManager.EXTRA_HEALTH, -1);
            int plugged = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
            int temperature = intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1);
            int voltage = intent.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1);
            int batteryLevel = (level * 100) / scale;

            // Get additional battery data (same as BatterySpec)
            int maxChargingCurrent = -1;
            int batteryCapacity = -1;
            int chargingSpeed = -1;

            BatteryManager batteryManager = (BatteryManager) context.getSystemService(Context.BATTERY_SERVICE);
            if (batteryManager != null) {
                try {
                    maxChargingCurrent = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
                    maxChargingCurrent = Math.abs(maxChargingCurrent);
                    batteryCapacity = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER);

                    if (maxChargingCurrent > 0 && voltage > 0) {
                        chargingSpeed = (maxChargingCurrent * voltage) / 1000000;
                    }
                } catch (Exception e) {
                    // Handle exceptions
                }
            }

            // Fallback calculations (same as BatterySpec)
            if (maxChargingCurrent <= 0 && status == BatteryManager.BATTERY_STATUS_CHARGING) {
                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                    maxChargingCurrent = 1500;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                    maxChargingCurrent = 500;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                    maxChargingCurrent = 1000;
                }
            }

            if (chargingSpeed <= 0 && status == BatteryManager.BATTERY_STATUS_CHARGING) {
                if (plugged == BatteryManager.BATTERY_PLUGGED_AC) {
                    chargingSpeed = 10;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_USB) {
                    chargingSpeed = 3;
                } else if (plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS) {
                    chargingSpeed = 5;
                }
            }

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

            boolean isChargerConnected = plugged == BatteryManager.BATTERY_PLUGGED_AC ||
                                       plugged == BatteryManager.BATTERY_PLUGGED_USB ||
                                       plugged == BatteryManager.BATTERY_PLUGGED_WIRELESS;

            boolean isBatterySaverMode = false;
            PowerManager powerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
            if (powerManager != null) {
                isBatterySaverMode = powerManager.isPowerSaveMode();
            }

            // Notify all registered callbacks from BatterySpec
            for (BatteryStateCallback callback : BatterySpec.getCallbacks()) {
                try {
                    callback.onBatteryStateChanged(batteryState, batteryLevel, isBatterySaverMode, batteryHealth, isChargerConnected, temperature, voltage, maxChargingCurrent, batteryCapacity, chargingSpeed, chargingType);
                } catch (Exception e) {
                    // Continue with other callbacks
                }
            }
        }
    }
}
