import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../tokens/app_tokens.dart';
import 'app_pin_kind.dart';

/// Dessine les icônes de repères aux couleurs du thème (ombre douce incluse).
abstract final class AppMapPinIcons {
  static const double _ratio = 3;
  static const double _scale = 1;
  static const double _width = 40;
  static const double _height = 52;

  /// Icône de [kind] ; l'ancre se règle avec [anchor].
  static Future<BitmapDescriptor> build(
    AppPinKind kind,
    AppTokens tokens,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_ratio * _scale);
    final shadow = Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    switch (kind) {
      case AppPinKind.pickup:
        const c = Offset(_width / 2, _height / 2);
        canvas
          ..drawCircle(c.translate(0, 1.5), 11, shadow)
          ..drawCircle(c, 11, Paint()..color = tokens.surface200)
          ..drawCircle(c, 8, Paint()..color = tokens.brand)
          ..drawCircle(c, 3, Paint()..color = tokens.surface200);
      case AppPinKind.driver:
        const c = Offset(_width / 2, _height / 2);
        final arrow = Path()
          ..moveTo(c.dx, c.dy - 8)
          ..lineTo(c.dx + 6.5, c.dy + 7)
          ..lineTo(c.dx, c.dy + 3.5)
          ..lineTo(c.dx - 6.5, c.dy + 7)
          ..close();
        canvas
          ..drawCircle(c.translate(0, 1.5), 15, shadow)
          ..drawCircle(c, 15, Paint()..color = tokens.surface200)
          ..drawCircle(c, 12.5, Paint()..color = tokens.ink)
          ..drawPath(arrow, Paint()..color = tokens.accent);
      case AppPinKind.dropoff:
        final path = Path()
          ..moveTo(_width / 2, _height - 4)
          ..cubicTo(8, 30, 6, 22, 6, 17)
          ..arcToPoint(
            const Offset(_width - 6, 17),
            radius: const Radius.circular(14),
          )
          ..cubicTo(_width - 6, 22, _width - 8, 30, _width / 2, _height - 4)
          ..close();
        canvas
          ..drawPath(path.shift(const Offset(0, 2)), shadow)
          ..drawPath(path, Paint()..color = tokens.accent)
          ..drawPath(
            path,
            Paint()
              ..color = tokens.surface200
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          )
          ..drawCircle(
            const Offset(_width / 2, 17),
            5,
            Paint()..color = tokens.onAccent,
          );
    }
    final image = await recorder.endRecording().toImage(
      (_width * _ratio * _scale).round(),
      (_height * _ratio * _scale).round(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(
      Uint8List.view(bytes!.buffer),
      imagePixelRatio: _ratio,
    );
  }

  /// Ancre de l'icône : centre pour la pastille, pointe pour l'épingle.
  static Offset anchor(AppPinKind kind) => switch (kind) {
    AppPinKind.pickup || AppPinKind.driver => const Offset(0.5, 0.5),
    AppPinKind.dropoff => const Offset(0.5, (_height - 4) / _height),
  };
}
