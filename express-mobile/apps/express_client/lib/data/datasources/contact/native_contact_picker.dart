import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:injectable/injectable.dart';

import 'contact_picker.dart';

/// Sélecteur de contacts du système : l'app ne reçoit que le numéro choisi,
/// sans permission d'accès au répertoire.
@LazySingleton(as: ContactPicker)
class NativeContactPicker implements ContactPicker {
  /// Crée le sélecteur.
  const NativeContactPicker();

  @override
  Future<String?> pickPhone() async =>
      (await FlutterNativeContactPicker().selectPhoneNumber())
          ?.selectedPhoneNumber;
}
