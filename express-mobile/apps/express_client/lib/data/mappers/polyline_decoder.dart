import '../models/order/geo_point_model.dart';

/// Décode un tracé encodé au format « polyline » de Google (précision 1e-5).
abstract final class PolylineDecoder {
  /// Points du tracé [encoded] ; liste vide si la chaîne est vide.
  static List<GeoPointModel> decode(String encoded) {
    final points = <GeoPointModel>[];
    var index = 0;
    var lat = 0;
    var lng = 0;
    int next() {
      var result = 0;
      var shift = 0;
      int byte;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20);
      return (result & 1) != 0 ? ~(result >> 1) : result >> 1;
    }

    while (index < encoded.length) {
      lat += next();
      lng += next();
      points.add(GeoPointModel(lat / 1e5, lng / 1e5));
    }
    return points;
  }
}
