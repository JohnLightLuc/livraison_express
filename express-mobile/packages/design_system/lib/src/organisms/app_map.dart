import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../context/app_context_x.dart';
import '../motion/app_motion_x.dart';
import '../tokens/app_curves.dart';
import '../tokens/app_durations.dart';
import 'app_map_pin.dart';
import 'app_map_pin_icons.dart';
import 'app_map_styles.dart';
import 'app_pin_kind.dart';
import 'app_route_trim.dart';

/// Carte Google aux couleurs Express (clair ou sombre selon le thème).
///
/// Si [fitPoints] n'est pas vide, la caméra s'ajuste pour les montrer tous.
class AppMap extends HookWidget {
  /// Crée la carte.
  const AppMap({
    required this.center,
    this.zoom = 12.5,
    this.pins = const [],
    this.polylines = const {},
    this.route = const [],
    this.fitPoints = const [],
    this.padding = EdgeInsets.zero,
    this.interactive = true,
    this.fitMargin = 64,
    super.key,
  });

  /// Centre initial (par défaut Abidjan côté apps).
  final LatLng center;

  /// Zoom initial.
  final double zoom;

  /// Repères affichés.
  final List<AppMapPin> pins;

  /// Tracés affichés.
  final Set<Polyline> polylines;

  /// Itinéraire dessiné progressivement (trait fin en fond, trait plein qui avance).
  final List<LatLng> route;

  /// Points à cadrer ; vide = caméra libre.
  final List<LatLng> fitPoints;

  /// Marges de la zone utile (sous les panneaux flottants).
  final EdgeInsets padding;

  /// Vrai si l'utilisateur peut déplacer la carte.
  final bool interactive;

  /// Marge autour des points cadrés, en pixels (à réduire sur une petite carte).
  final double fitMargin;

  static const double _singlePointZoom = 14.5;
  static const int _lineWidth = 5;
  static const int _casingExtra = 3;
  static const int _steps = 60;
  static const Duration _fitDelay = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final controller = useRef<GoogleMapController?>(null);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tokens = context.tokens;
    final drawing = useAnimationController(
      duration: context.motion(AppDurations.routeDraw),
    );
    final routeKey = route.isEmpty
        ? ''
        : '${route.length}:${route.first.latitude},${route.last.longitude}';
    useEffect(() {
      if (route.length > 1) drawing.forward(from: 0);
      return null;
    }, [routeKey]);
    final icons = useFuture(
      useMemoized(
        () async => {
          for (final kind in AppPinKind.values)
            kind: await AppMapPinIcons.build(kind, tokens),
        },
        [dark],
      ),
    ).data;
    final fitKey = fitPoints
        .map((p) => '${p.latitude},${p.longitude}')
        .join('|');
    useEffect(() {
      final map = controller.value;
      if (map != null && fitPoints.isNotEmpty) _fit(map, fitPoints, fitMargin);
      return null;
    }, [fitKey]);
    return AnimatedBuilder(
      animation: drawing,
      builder: (context, _) => GoogleMap(
        initialCameraPosition: CameraPosition(target: center, zoom: zoom),
        style: dark ? AppMapStyles.dark : AppMapStyles.light,
        markers: {
          if (icons != null)
            for (final pin in pins)
              Marker(
                markerId: MarkerId(pin.id),
                position: pin.position,
                icon: icons[pin.kind]!,
                anchor: AppMapPinIcons.anchor(pin.kind),
              ),
        },
        polylines: {
          ...polylines,
          if (route.length > 1)
            ..._routeLines(tokens.brand, tokens.surface200, drawing.value),
        },
        padding: padding,
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: false,
        scrollGesturesEnabled: interactive,
        zoomGesturesEnabled: interactive,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        onMapCreated: (c) {
          controller.value = c;
          if (fitPoints.isNotEmpty) _fit(c, fitPoints, fitMargin);
        },
      ),
    );
  }

  Set<Polyline> _routeLines(Color color, Color casing, double t) {
    final progress =
        (AppCurves.emphasized.transform(t) * _steps).round() / _steps;
    return {
      Polyline(
        polylineId: const PolylineId('route-casing'),
        points: route,
        color: casing,
        width: _lineWidth + _casingExtra,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
      Polyline(
        polylineId: const PolylineId('route-base'),
        points: route,
        color: color.withValues(alpha: 0.3),
        width: _lineWidth,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
      Polyline(
        polylineId: const PolylineId('route-progress'),
        points: AppRouteTrim.partial(route, progress),
        color: color,
        width: _lineWidth,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    };
  }

  static Future<void> _fit(
    GoogleMapController map,
    List<LatLng> points,
    double margin,
  ) async {
    // La carte n'a pas encore sa taille définitive à sa création : on attend.
    await Future<void>.delayed(_fitDelay);
    if (points.length == 1) {
      await map.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, _singlePointZoom),
      );
      return;
    }
    var south = points.first.latitude;
    var north = south;
    var west = points.first.longitude;
    var east = west;
    for (final p in points) {
      if (p.latitude < south) south = p.latitude;
      if (p.latitude > north) north = p.latitude;
      if (p.longitude < west) west = p.longitude;
      if (p.longitude > east) east = p.longitude;
    }
    await map.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(south, west),
          northeast: LatLng(north, east),
        ),
        margin,
      ),
    );
  }
}
