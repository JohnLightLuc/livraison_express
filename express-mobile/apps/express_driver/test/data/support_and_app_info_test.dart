import 'package:core/core.dart';
import 'package:express_driver/data/datasources/auth/network_exception.dart';
import 'package:express_driver/data/datasources/config/config_remote_data_source.dart';
import 'package:express_driver/data/datasources/support/support_launcher.dart';
import 'package:express_driver/data/local/app_info_source.dart';
import 'package:express_driver/data/models/config/driver_config_model.dart';
import 'package:express_driver/data/repositories/app_info_repository_impl.dart';
import 'package:express_driver/data/repositories/support_repository_impl.dart';
import 'package:express_driver/domain/entities/settings/app_version.dart';
import 'package:express_driver/domain/entities/support/support_channel.dart';
import 'package:express_driver/domain/entities/support/support_contacts.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLauncher implements SupportLauncher {
  FakeLauncher({this.opens = true, this.throws = false});

  final bool opens;
  final bool throws;
  final List<String> contacts = [];

  @override
  Future<bool> launch(SupportChannel channel, String contact) async {
    if (throws) throw StateError('boom');
    contacts.add(contact);
    return opens;
  }
}

class FakeConfig implements ConfigRemoteDataSource {
  FakeConfig(this.config);

  final DriverConfigModel? config;

  @override
  Future<DriverConfigModel> read() async =>
      config ?? (throw const NetworkException());
}

class FakeAppInfo implements AppInfoSource {
  @override
  Future<({String version, String build})> read() async =>
      (version: '0.1.0', build: '7');
}

void main() {
  test('contact : réussi, aucune application, erreur inattendue', () async {
    final launcher = FakeLauncher();
    final config = FakeConfig(
      const DriverConfigModel(
        phone: '+2250701',
        whatsapp: '2250701',
        email: 'a@b.ci',
      ),
    );
    expect(
      await SupportRepositoryImpl(launcher, config).open(SupportChannel.phone),
      const Success<void>(null),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(opens: false),
        config,
      ).open(SupportChannel.email),
      const ErrorResult<void>(NotFoundFailure()),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(throws: true),
        config,
      ).open(SupportChannel.whatsapp),
      const ErrorResult<void>(UnknownFailure()),
    );
  });

  test('contact : le numéro vient du serveur', () async {
    final launcher = FakeLauncher();
    final repository = SupportRepositoryImpl(
      launcher,
      FakeConfig(const DriverConfigModel(phone: '+2250701', hours: '8h-20h')),
    );
    await repository.open(SupportChannel.phone);
    expect(launcher.contacts, ['+2250701']);
    expect(
      await repository.open(SupportChannel.email),
      const ErrorResult<void>(NotFoundFailure()),
    );
    expect(
      await repository.readContacts(),
      const Success(SupportContacts(phone: '+2250701', hours: '8h-20h')),
    );
    expect(
      await SupportRepositoryImpl(launcher, FakeConfig(null)).readContacts(),
      const ErrorResult<SupportContacts>(NetworkFailure()),
    );
  });

  test("la version de l'application est convertie en entité", () async {
    expect(
      await AppInfoRepositoryImpl(FakeAppInfo()).readVersion(),
      const Success<AppVersion>(AppVersion(name: '0.1.0', build: '7')),
    );
  });
}
