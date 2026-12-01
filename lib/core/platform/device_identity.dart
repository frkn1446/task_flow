import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/platform/device_class.dart';

/// Who this installation is: a stable id plus the detected device class.
class DeviceIdentity {
  const new({required this.id, required this.deviceClass});

  final String id;
  final DeviceClass deviceClass;
}

/// Creates `device_id` on first launch (it never changes afterwards) and
/// refreshes `device_class` from the detected [deviceClass] on every launch
/// (DATA_MODEL §7).
Future<DeviceIdentity> ensureDeviceIdentity({
  required AppMetaStore store,
  required IdGenerator ids,
  required DeviceClass deviceClass,
}) async {
  var id = await store.get(AppMetaKeys.deviceId);
  if (id == null || id.isEmpty) {
    id = ids.newId();
    await store.set(AppMetaKeys.deviceId, id);
  }
  await store.set(AppMetaKeys.deviceClass, deviceClass.storageName);
  return DeviceIdentity(id: id, deviceClass: deviceClass);
}
