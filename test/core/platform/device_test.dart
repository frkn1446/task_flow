import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/platform/platform.dart';

void main() {
  group('detectDeviceClass', () {
    DeviceClass detect(double side, {bool desktop = false}) =>
        detectDeviceClass(shortestSideDp: side, isDesktopPlatform: desktop);

    test('phone below 600 dp, tablet from 600 dp', () {
      expect(detect(360), DeviceClass.phone);
      expect(detect(599.9), DeviceClass.phone);
      expect(detect(600), DeviceClass.tablet);
      expect(detect(800), DeviceClass.tablet);
    });

    test('desktop platforms are always desktop', () {
      expect(detect(300, desktop: true), DeviceClass.desktop);
      expect(detect(1200, desktop: true), DeviceClass.desktop);
    });

    test('visible_on bits and storage names', () {
      expect(DeviceClass.phone.visibleOnBit, 1);
      expect(DeviceClass.tablet.visibleOnBit, 2);
      expect(DeviceClass.desktop.visibleOnBit, 4);
      expect(DeviceClass.fromStorage('tablet'), DeviceClass.tablet);
      expect(DeviceClass.fromStorage('fridge'), isNull);
      expect(DeviceClass.fromStorage(null), isNull);
      expect(DeviceClass.desktop.storageName, 'desktop');
    });
  });

  group('ensureDeviceIdentity', () {
    late AppDatabase db;
    late AppMetaStore store;
    late UuidV7Generator ids;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      store = AppMetaStore(db);
      ids = UuidV7Generator(FixedClock(DateTime.utc(2026, 12)));
    });
    tearDown(() => db.close());

    Future<DeviceIdentity> ensure(DeviceClass deviceClass) =>
        ensureDeviceIdentity(store: store, ids: ids, deviceClass: deviceClass);

    test('creates the id once and keeps it', () async {
      final first = await ensure(DeviceClass.phone);
      expect(isUuidV7(first.id), isTrue);
      final second = await ensure(DeviceClass.phone);
      expect(second.id, first.id);
    });

    test('replaces an empty stored id', () async {
      await store.set(AppMetaKeys.deviceId, '');
      final identity = await ensure(DeviceClass.phone);
      expect(isUuidV7(identity.id), isTrue);
      expect(await store.get(AppMetaKeys.deviceId), identity.id);
    });

    test('refreshes the device class on every launch', () async {
      await ensure(DeviceClass.phone);
      expect(await store.get(AppMetaKeys.deviceClass), 'phone');
      final identity = await ensure(DeviceClass.tablet);
      expect(identity.deviceClass, DeviceClass.tablet);
      expect(await store.get(AppMetaKeys.deviceClass), 'tablet');
    });
  });
}
