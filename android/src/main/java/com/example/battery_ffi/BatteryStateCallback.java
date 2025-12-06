package com.example.battery_ffi;

import com.example.battery_ffi.BatteryState;

import androidx.annotation.Keep;

@Keep
public interface BatteryStateCallback {
    void onBatteryStateChanged(BatteryState newState, int batteryLevel, boolean isBatterySaverMode, BatteryHealth batteryHealth, boolean isChargerConnected, int temperature, int voltage, int maxChargingCurrent, int batteryCapacity, int chargingSpeed, String chargingType);
}
