package com.example.battery_ffi;

import androidx.annotation.Keep;

@Keep
public enum BatteryHealth {
    unknown, good, overheat, dead, over_voltage, unspecified_failure, cold
}
