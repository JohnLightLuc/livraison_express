import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/auth/photo_source.dart';
import 'document_photo_data_source.dart';
import 'permission_denied_exception.dart';

/// Photos via l'appareil photo ou la galerie (plugin `image_picker`).
@LazySingleton(as: DocumentPhotoDataSource)
class ImagePickerDocumentPhotoDataSource implements DocumentPhotoDataSource {
  final ImagePicker _picker = ImagePicker();

  static const int _maxSidePixels = 1600;
  static const int _jpegQuality = 85;

  @override
  Future<String?> pick({
    required PhotoSource source,
    required bool frontCamera,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        preferredCameraDevice: frontCamera
            ? CameraDevice.front
            : CameraDevice.rear,
        maxWidth: _maxSidePixels.toDouble(),
        maxHeight: _maxSidePixels.toDouble(),
        imageQuality: _jpegQuality,
      );
      return file?.path;
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
        throw const PermissionDeniedException();
      }
      rethrow;
    }
  }
}
