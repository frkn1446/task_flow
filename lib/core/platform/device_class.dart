/// The kind of device the app runs on (DESIGN §2, DATA_MODEL `visible_on`).
enum DeviceClass {
  phone(visibleOnBit: 1),
  tablet(visibleOnBit: 2),
  desktop(visibleOnBit: 4);

  new({required this.visibleOnBit});

  /// Bit in `visible_on` that selects records for this class.
  final int visibleOnBit;

  /// The class stored in `app_meta.device_class`.
  String get storageName => name;

  /// Reads a stored class; `null` for unknown text.
  static DeviceClass? fromStorage(String? text) {
    for (final value in values) {
      if (value.name == text) return value;
    }
    return null;
  }
}

/// Width from which master and detail sit side by side (DESIGN §2.2,
/// ROADMAP 4.5.1).
const twoPaneWidthDp = 840.0;

/// Shortest screen side from which a device counts as a tablet (DESIGN §2.2).
const tabletShortestSideDp = 600.0;

/// Phone below [tabletShortestSideDp] on the shortest side, tablet from
/// there; desktop platforms are always [DeviceClass.desktop].
DeviceClass detectDeviceClass({
  required double shortestSideDp,
  required bool isDesktopPlatform,
}) {
  if (isDesktopPlatform) return DeviceClass.desktop;
  return shortestSideDp >= tabletShortestSideDp
      ? DeviceClass.tablet
      : DeviceClass.phone;
}
