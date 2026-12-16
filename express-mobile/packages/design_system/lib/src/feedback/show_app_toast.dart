import 'package:flutter/widgets.dart';

import 'app_toast_card.dart';
import 'app_toast_tone.dart';

/// Affiche un toast au-dessus de l'écran courant.
void showAppToast(
  BuildContext context,
  String message, {
  AppToastTone tone = AppToastTone.neutral,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => AppToastCard(
      message: message,
      tone: tone,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}
