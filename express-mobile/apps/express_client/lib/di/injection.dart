import 'package:injectable/injectable.dart';

import 'get_it_instance.dart';
import 'injection.config.dart';

export 'get_it_instance.dart';

/// Initialise l'injection pour l'environnement [env] (`dev`, `prod`, `test`).
///
/// Le backend n'étant pas opérationnel, tous les environnements utilisent les simulacres.
@InjectableInit()
Future<void> configureDependencies(String env) async {
  await getIt.init(environment: env);
}
