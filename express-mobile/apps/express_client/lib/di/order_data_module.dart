import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../data/datasources/order/geolocator_location_data_source.dart';
import '../data/datasources/order/location_data_source.dart';
import 'google_maps_config.dart';

/// Client HTTP des services Google et position de l'appareil.
@module
abstract class OrderDataModule {
  /// Client HTTP nu : l'URL contient la clé Google, elle ne doit jamais être journalisée.
  @lazySingleton
  Dio get dio => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );

  /// Position de l'appareil, nommée par géocodage inverse si la clé est fournie.
  @lazySingleton
  LocationDataSource location(Dio dio) =>
      GeolocatorLocationDataSource(dio, GoogleMapsConfig.apiKey);
}
