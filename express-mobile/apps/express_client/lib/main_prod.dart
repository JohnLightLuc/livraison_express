import 'app/bootstrap.dart';

/// Point d'entrée de production (simulacres tant que le backend n'est pas branché).
void main() => bootstrap(environment: 'prod');
