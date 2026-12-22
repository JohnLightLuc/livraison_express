import 'package:injectable/injectable.dart';

import '../../entities/order/delivery_mode.dart';
import '../../entities/order/price_range.dart';
import '../../entities/order/route_quote.dart';

/// Calcule prix recommandé et fourchette d'un mode de livraison.
///
/// Prix recommandé = prix standard × coefficient du mode ; fourchette de 70 % à
/// 150 % du recommandé ; tout est arrondi aux 50 FCFA les plus proches.
@injectable
class ComputePriceRangeUseCase {
  /// Crée le cas d'usage.
  const ComputePriceRangeUseCase();

  /// Pas d'arrondi, en FCFA.
  static const int step = 50;

  /// Borne basse de la fourchette (part du recommandé).
  static const double minRatio = 0.7;

  /// Borne haute de la fourchette (part du recommandé).
  static const double maxRatio = 1.5;

  /// Fourchette de [mode] pour un [standardPrice] donné.
  PriceRange call({required int standardPrice, required DeliveryMode mode}) {
    final recommended = _round(standardPrice * mode.priceFactor);
    return PriceRange(
      recommended: recommended,
      min: _round(recommended * minRatio),
      max: _round(recommended * maxRatio),
    );
  }

  /// Fourchette de [mode] pour [quote] : celle du serveur si elle existe, sinon calculée.
  PriceRange forQuote(RouteQuote quote, DeliveryMode mode) =>
      quote.modes[mode] ?? call(standardPrice: quote.standardPrice, mode: mode);

  int _round(double value) => (value / step).round() * step;
}
