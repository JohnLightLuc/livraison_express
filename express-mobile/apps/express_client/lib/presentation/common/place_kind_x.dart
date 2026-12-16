import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/order/place_kind.dart';

/// Icône d'une [PlaceKind].
extension PlaceKindX on PlaceKind {
  /// Icône de la catégorie.
  IconData get icon => switch (this) {
    PlaceKind.place => AppIcons.mapPin,
    PlaceKind.shop => AppIcons.shop,
    PlaceKind.food => AppIcons.food,
    PlaceKind.health => AppIcons.health,
    PlaceKind.transport => AppIcons.transport,
    PlaceKind.area => AppIcons.area,
  };
}
