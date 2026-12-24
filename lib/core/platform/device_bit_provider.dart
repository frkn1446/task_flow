import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/platform/device_class.dart';

part 'device_bit_provider.g.dart';

/// The `visible_on` bit of this device, for what has no screen of its own to
/// measure: the calendar, the notifications and the widgets. The app sets it
/// at start; a phone until then.
@Riverpod(keepAlive: true)
class DeviceBit extends _$DeviceBit {
  @override
  int build() => DeviceClass.phone.visibleOnBit;

  // A setter would hide that listeners are told.
  // ignore: use_setters_to_change_properties
  void use(int bit) => state = bit;
}
