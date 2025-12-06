package com.example.battery_ffi;

import androidx.annotation.Keep;

@Keep
public enum BatteryState {
    unknown,
    charging,
    discharging,
    notCharging,
    full
}
