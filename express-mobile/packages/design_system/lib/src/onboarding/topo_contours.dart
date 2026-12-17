import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Lignes de niveau d'un relief imaginaire, calculées une fois par taille d'écran.
abstract final class TopoContours {
  static const double _cell = 18;
  static const double _lowest = -1.8;
  static const double _step = 0.45;
  static const int _levels = 9;

  // Segments de chaque cas du « marching squares » : paires d'arêtes
  // (0 haut, 1 droite, 2 bas, 3 gauche). Bits : haut-gauche 8, haut-droite 4,
  // bas-droite 2, bas-gauche 1.
  static const List<List<int>> _cases = [
    [],
    [3, 2],
    [2, 1],
    [3, 1],
    [0, 1],
    [0, 3, 1, 2],
    [0, 2],
    [0, 3],
    [0, 3],
    [0, 2],
    [0, 1, 3, 2],
    [0, 1],
    [3, 1],
    [2, 1],
    [3, 2],
    [],
  ];

  static Size? _cachedSize;
  static List<Path> _cachedPaths = const [];

  /// Deux chemins couvrant [size] : les courbes secondaires puis les courbes maîtresses.
  static List<Path> pathsFor(Size size) {
    if (_cachedSize == size) return _cachedPaths;
    _cachedSize = size;
    final minor = Path();
    final major = Path();
    for (var i = 0; i < _levels; i++) {
      (i % 3 == 0 ? major : minor).addPath(_trace(size, i), Offset.zero);
    }
    _cachedPaths = [minor, major];
    return _cachedPaths;
  }

  static double _height(double x, double y, double unit) {
    final u = x / unit * 4;
    final v = y / unit * 4;
    return math.sin(u * 1.7 + math.sin(v * 1.3) * 1.5) +
        0.8 * math.sin(v * 1.1 + u * 0.9) +
        0.6 * math.sin((u + v) * 0.7);
  }

  static Path _trace(Size size, int index) {
    final level = _lowest + _step * index;
    final columns = (size.width / _cell).ceil();
    final rows = (size.height / _cell).ceil();
    double at(int c, int r) => _height(c * _cell, r * _cell, size.width);
    final path = Path();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final tl = at(c, r);
        final tr = at(c + 1, r);
        final br = at(c + 1, r + 1);
        final bl = at(c, r + 1);
        final code =
            (tl > level ? 8 : 0) |
            (tr > level ? 4 : 0) |
            (br > level ? 2 : 0) |
            (bl > level ? 1 : 0);
        final edges = _cases[code];
        for (var k = 0; k < edges.length; k += 2) {
          final a = _onEdge(edges[k], c, r, tl, tr, br, bl, level);
          final b = _onEdge(edges[k + 1], c, r, tl, tr, br, bl, level);
          path
            ..moveTo(a.dx, a.dy)
            ..lineTo(b.dx, b.dy);
        }
      }
    }
    return path;
  }

  static Offset _onEdge(
    int edge,
    int c,
    int r,
    double tl,
    double tr,
    double br,
    double bl,
    double level,
  ) {
    final x = c * _cell;
    final y = r * _cell;
    double t(double from, double to) => (level - from) / (to - from);
    switch (edge) {
      case 0:
        return Offset(x + _cell * t(tl, tr), y);
      case 1:
        return Offset(x + _cell, y + _cell * t(tr, br));
      case 2:
        return Offset(x + _cell * t(bl, br), y + _cell);
      default:
        return Offset(x, y + _cell * t(tl, bl));
    }
  }
}
