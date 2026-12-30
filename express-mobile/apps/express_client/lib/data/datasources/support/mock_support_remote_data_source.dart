import 'package:injectable/injectable.dart';

import '../../models/support/support_contacts_model.dart';
import 'support_remote_data_source.dart';

/// Coordonnées fictives, sans serveur.
@lazySingleton
class MockSupportRemoteDataSource implements SupportRemoteDataSource {
  /// Crée le simulacre.
  const MockSupportRemoteDataSource();

  @override
  Future<SupportContactsModel> read() async => const SupportContactsModel(
    phone: '+2250700000000',
    whatsapp: '2250700000000',
    email: 'support@express.ci',
    hours: 'Tous les jours, de 8h à 20h',
  );
}
