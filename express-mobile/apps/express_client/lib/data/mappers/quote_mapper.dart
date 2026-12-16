import '../../domain/entities/order/geo_point.dart';
import '../../domain/entities/order/route_quote.dart';
import '../models/order/quote_model.dart';

/// Convertit [QuoteModel] en [RouteQuote].
abstract final class QuoteMapper {
  /// Entité métier.
  static RouteQuote toEntity(QuoteModel model) => RouteQuote(
    distanceKm: model.distanceKm,
    durationMinutes: model.durationMinutes,
    standardPrice: model.standardPrice,
    path: [for (final p in model.path) GeoPoint(p.latitude, p.longitude)],
  );
}
