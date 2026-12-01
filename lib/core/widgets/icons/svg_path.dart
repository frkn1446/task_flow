import 'dart:ui';

final _token = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?');
final _command = RegExp(r'^[A-Za-z]$');

/// Parses SVG path data (`M L H V C S A Z`, absolute and relative) into a
/// [Path]. Only the commands the embedded icon set uses are supported;
/// anything else throws a [FormatException], so a typo fails in tests.
Path parseSvgPath(String data) {
  final tokens = _token.allMatches(data).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cmd = '';
  var x = 0.0;
  var y = 0.0;
  var startX = 0.0;
  var startY = 0.0;
  double? lastCtrlX;
  double? lastCtrlY;

  double number() {
    if (i >= tokens.length) throw FormatException('Path ended early', data);
    return double.parse(tokens[i++]);
  }

  while (i < tokens.length) {
    if (_command.hasMatch(tokens[i])) {
      cmd = tokens[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final rel = cmd == cmd.toLowerCase();
    var ctrlX = double.nan;
    var ctrlY = double.nan;
    switch (cmd.toUpperCase()) {
      case 'M':
        final nx = number() + (rel ? x : 0);
        final ny = number() + (rel ? y : 0);
        path.moveTo(nx, ny);
        x = startX = nx;
        y = startY = ny;
      case 'L':
        final nx = number() + (rel ? x : 0);
        final ny = number() + (rel ? y : 0);
        path.lineTo(nx, ny);
        x = nx;
        y = ny;
      case 'H':
        x = number() + (rel ? x : 0);
        path.lineTo(x, y);
      case 'V':
        y = number() + (rel ? y : 0);
        path.lineTo(x, y);
      case 'C':
        final x1 = number() + (rel ? x : 0);
        final y1 = number() + (rel ? y : 0);
        final x2 = number() + (rel ? x : 0);
        final y2 = number() + (rel ? y : 0);
        final nx = number() + (rel ? x : 0);
        final ny = number() + (rel ? y : 0);
        path.cubicTo(x1, y1, x2, y2, nx, ny);
        ctrlX = x2;
        ctrlY = y2;
        x = nx;
        y = ny;
      case 'S':
        final x1 = lastCtrlX == null ? x : 2 * x - lastCtrlX;
        final y1 = lastCtrlY == null ? y : 2 * y - lastCtrlY;
        final x2 = number() + (rel ? x : 0);
        final y2 = number() + (rel ? y : 0);
        final nx = number() + (rel ? x : 0);
        final ny = number() + (rel ? y : 0);
        path.cubicTo(x1, y1, x2, y2, nx, ny);
        ctrlX = x2;
        ctrlY = y2;
        x = nx;
        y = ny;
      case 'A':
        final rx = number();
        final ry = number();
        final rotation = number();
        final large = number() != 0;
        final sweep = number() != 0;
        final nx = number() + (rel ? x : 0);
        final ny = number() + (rel ? y : 0);
        path.arcToPoint(
          Offset(nx, ny),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: large,
          clockwise: sweep,
        );
        x = nx;
        y = ny;
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unsupported path command $cmd', data);
    }
    lastCtrlX = ctrlX.isNaN ? null : ctrlX;
    lastCtrlY = ctrlY.isNaN ? null : ctrlY;
  }
  return path;
}
