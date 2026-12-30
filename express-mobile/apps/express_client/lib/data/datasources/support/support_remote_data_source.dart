import '../../models/support/support_contacts_model.dart';

/// Coordonnées d'Express réglées sur le serveur.
abstract interface class SupportRemoteDataSource {
  /// Lit les coordonnées.
  Future<SupportContactsModel> read();
}
