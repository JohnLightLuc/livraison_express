import 'package:flutter/material.dart';

import '../context/app_context_x.dart';
import '../tokens/app_spacing.dart';

/// Trajet en deux arrêts : pastille du retrait, trait, pastille de la livraison.
class AppRouteStops extends StatelessWidget {
  /// Crée le trajet.
  const AppRouteStops({required this.pickup, required this.dropoff, super.key});

  /// Lieu de retrait.
  final String pickup;

  /// Lieu de livraison.
  final String dropoff;

  static const double _dot = 10;
  static const double _rail = 2;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = context.text.label;
    Widget stop(String text) =>
        Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1 + 2),
            child: Column(
              children: [
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.brand, width: _rail),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: _rail,
                    margin: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s1 / 2,
                    ),
                    color: tokens.line,
                  ),
                ),
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                stop(pickup),
                const SizedBox(height: AppSpacing.s2),
                stop(dropoff),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
