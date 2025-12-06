import 'package:battery_ffi/android/kotlin_bindings.g.dart';
import 'package:battery_plus_platform_interface/battery_plus_platform_interface.dart';
import 'package:jni/jni.dart';

class BatteryInfoAndroidWrapper implements BatteryPlatform {
  BatterySpec? _instance;

  BatterySpec get instance {
    final context = Jni.androidApplicationContext;
    _instance = BatterySpec();
    _instance?.setContext(context);
    return _instance!;
  }

  @override
  // TODO: implement batteryLevel
  Future<int> get batteryLevel => throw UnimplementedError();

  @override
  // TODO: implement batteryState
  Future<BatteryState> get batteryState => throw UnimplementedError();

  @override
  // TODO: implement isInBatterySaveMode
  Future<bool> get isInBatterySaveMode => throw UnimplementedError();

  @override
  // TODO: implement onBatteryStateChanged
  Stream<BatteryState> get onBatteryStateChanged => throw UnimplementedError();
}
