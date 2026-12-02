/// One drawing primitive of an icon, on a 24 × 24 grid.
sealed class IconShape {
  const new({this.filled = false});

  /// Filled instead of stroked.
  final bool filled;
}

/// SVG path data.
class PathShape extends IconShape {
  const new(this.data, {super.filled});

  final String data;
}

class CircleShape extends IconShape {
  const new(this.cx, this.cy, this.r, {super.filled});

  final double cx;
  final double cy;
  final double r;
}

class RectShape extends IconShape {
  const new(
    this.x,
    this.y,
    this.width,
    this.height, {
    this.radius = 0,
    super.filled,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
}

/// A line icon: shapes on a 24 × 24 grid, drawn with round caps and joins.
class AppIconData {
  const new(this.name, this.shapes);

  final String name;
  final List<IconShape> shapes;
}

/// The embedded icon set: one family of line icons (DESIGN §6 rule 4),
/// drawn from the shapes of the approved theme drafts
/// (`docs/design/ref/*.dc.html`). No font, no network.
abstract final class AppIcons {
  static const today = AppIconData('today', [
    CircleShape(12, 12, 8.5),
    PathShape('M12 7.5V12l3 2'),
  ]);

  static const calendar = AppIconData('calendar', [
    RectShape(3.5, 5, 17, 15, radius: 2.5),
    PathShape('M3.5 10h17M8 3v4M16 3v4'),
  ]);

  static const projects = AppIconData('projects', [
    RectShape(4, 4, 7, 7, radius: 2),
    RectShape(13, 4, 7, 7, radius: 2),
    RectShape(4, 13, 7, 7, radius: 2),
    RectShape(13, 13, 7, 7, radius: 2),
  ]);

  static const stats = AppIconData('stats', [
    PathShape('M5 19V11M12 19V5M19 19v-6'),
  ]);

  static const settings = AppIconData('settings', [
    PathShape('M4 7h10M18 7h2M4 17h4M12 17h8'),
    CircleShape(16, 7, 2),
    CircleShape(10, 17, 2),
  ]);

  static const add = AppIconData('add', [PathShape('M12 5v14M5 12h14')]);

  static const remove = AppIconData('remove', [PathShape('M5 12h14')]);

  static const check = AppIconData('check', [
    PathShape('M5 12.5l4.5 4.5L19 7'),
  ]);

  static const close = AppIconData('close', [
    PathShape('M6 6l12 12M18 6L6 18'),
  ]);

  static const chevronRight = AppIconData('chevronRight', [
    PathShape('M9 6l6 6-6 6'),
  ]);

  static const chevronLeft = AppIconData('chevronLeft', [
    PathShape('M15 6l-6 6 6 6'),
  ]);

  static const chevronDown = AppIconData('chevronDown', [
    PathShape('M6 9l6 6 6-6'),
  ]);

  static const chevronUp = AppIconData('chevronUp', [
    PathShape('M6 15l6-6 6 6'),
  ]);

  static const play = AppIconData('play', [
    PathShape('M8 5.5v13l11-6.5z', filled: true),
  ]);

  static const pause = AppIconData('pause', [
    RectShape(6, 5, 4, 14, radius: 1.2, filled: true),
    RectShape(14, 5, 4, 14, radius: 1.2, filled: true),
  ]);

  static const search = AppIconData('search', [
    CircleShape(11, 11, 6.5),
    PathShape('M16 16l4.5 4.5'),
  ]);

  static const sparkle = AppIconData('sparkle', [
    PathShape('M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z'),
  ]);

  static const restore = AppIconData('restore', [
    PathShape('M20 12A8 8 0 1 1 17.14 5.87M20 4v5h-5'),
  ]);

  static const bolt = AppIconData('bolt', [
    PathShape('M13 2L4 14h7l-1 8 9-12h-7z'),
  ]);

  static const document = AppIconData('document', [
    PathShape('M6 3h9l4 4v14H6z'),
    PathShape('M14 3v5h5M9 13h7M9 17h5'),
  ]);

  static const more = AppIconData('more', [
    CircleShape(5, 12, 1.4),
    CircleShape(12, 12, 1.4),
    CircleShape(19, 12, 1.4),
  ]);

  /// Three bars: the handle for drag-to-reorder.
  static const dragHandle = AppIconData('dragHandle', [
    PathShape('M5 8h14M5 12h14M5 16h14'),
  ]);

  static const flag = AppIconData('flag', [
    PathShape('M5 21V4M5 5h12l-2 4 2 4H5'),
  ]);

  /// Every icon, for the gallery and tests.
  static const List<AppIconData> all = [
    today,
    calendar,
    projects,
    stats,
    settings,
    add,
    remove,
    check,
    close,
    chevronLeft,
    chevronRight,
    chevronDown,
    chevronUp,
    play,
    pause,
    search,
    sparkle,
    restore,
    bolt,
    document,
    more,
    dragHandle,
    flag,
  ];
}
