import 'package:injectable/injectable.dart';

import '../../models/config/driver_config_model.dart';
import 'config_remote_data_source.dart';

/// Réglages fictifs, sans serveur.
@lazySingleton
class MockConfigRemoteDataSource implements ConfigRemoteDataSource {
  /// Crée le simulacre.
  const MockConfigRemoteDataSource();

  @override
  Future<DriverConfigModel> read() async => const DriverConfigModel(
    phone: '+2250700000000',
    whatsapp: '2250700000000',
    email: 'support@express.ci',
    hours: 'Tous les jours, de 8h à 20h',
    depositNumbers: [(label: 'Wave', number: '+2250700000000')],
    online: (
      min: 500,
      max: 500000,
      methods: [
        (id: 'wave', label: 'Wave'),
        (id: 'orange', label: 'Orange Money'),
      ],
    ),
  );
}
