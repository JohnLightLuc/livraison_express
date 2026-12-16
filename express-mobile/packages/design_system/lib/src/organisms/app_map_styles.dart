/// Styles Google Maps aux couleurs Express : routes lisibles, commerces et
/// transports masqués pour garder une carte calme.
abstract final class AppMapStyles {
  /// Style clair : sable et ivoire, eau vert sauge.
  static const String light = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f2efe7"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#6b675c"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#f7f5f0"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#dfe8dc"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#fbf3df"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#f0dca8"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#e4dfd2"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#cfdfd8"}]},
  {"featureType":"administrative","elementType":"geometry.stroke","stylers":[{"color":"#d9d3c4"}]}
]
''';

  /// Style sombre : vert nuit, routes discrètes.
  static const String dark = '''
[
  {"elementType":"geometry","stylers":[{"color":"#101c17"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#8fa397"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#0b1511"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#14261e"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#1d2d26"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#243730"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3a3320"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#0e1a15"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#0a2a22"}]},
  {"featureType":"administrative","elementType":"geometry.stroke","stylers":[{"color":"#263830"}]}
]
''';
}
