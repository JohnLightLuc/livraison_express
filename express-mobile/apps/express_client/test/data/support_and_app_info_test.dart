import 'package:core/core.dart';
import 'package:express_client/data/datasources/auth/network_exception.dart';
import 'package:express_client/data/datasources/support/api_support_remote_data_source.dart';
import 'package:express_client/data/datasources/support/support_launcher.dart';
import 'package:express_client/data/datasources/support/support_remote_data_source.dart';
import 'package:express_client/data/local/app_info_source.dart';
import 'package:express_client/data/models/support/support_contacts_model.dart';
import 'package:express_client/data/repositories/app_info_repository_impl.dart';
import 'package:express_client/data/repositories/support_repository_impl.dart';
import 'package:express_client/domain/entities/settings/app_version.dart';
import 'package:express_client/domain/entities/support/support_channel.dart';
import 'package:express_client/domain/entities/support/support_contacts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/routed_server.dart';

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

class FakeRemote implements SupportRemoteDataSource {
  FakeRemote(this.model);

  SupportContactsModel? model;
  int reads = 0;

  @override
  Future<SupportContactsModel> read() async {
    reads++;
    return model ?? (throw const NetworkException());
  }
}

class FakeAppInfo implements AppInfoSource {
  @override
  Future<({String version, String build})> read() async =>
      (version: '0.1.0', build: '7');
}

const _full = SupportContactsModel(
  phone: '+2250701',
  whatsapp: '2250701',
  email: 'a@b.ci',
  hours: '8h-20h',
);

void main() {
  test('contact : réussi, aucune application, erreur inattendue', () async {
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(),
        FakeRemote(_full),
      ).open(SupportChannel.phone),
      const Success<void>(null),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(opens: false),
        FakeRemote(_full),
      ).open(SupportChannel.email),
      const ErrorResult<void>(NotFoundFailure()),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(throws: true),
        FakeRemote(_full),
      ).open(SupportChannel.whatsapp),
      const ErrorResult<void>(UnknownFailure()),
    );
  });

  test('contact : les coordonnées viennent du serveur', () async {
    final launcher = FakeLauncher();
    final repository = SupportRepositoryImpl(
      launcher,
      FakeRemote(const SupportContactsModel(phone: '+2250701', hours: '8h')),
    );
    expect(
      await repository.readContacts(),
      const Success(SupportContacts(phone: '+2250701', hours: '8h')),
    );
    await repository.open(SupportChannel.phone);
    expect(launcher.contacts, ['+2250701']);
    expect(
      await repository.open(SupportChannel.email),
      const ErrorResult<void>(NotFoundFailure()),
    );
  });

  test(
    "contact : la dernière lecture est gardée, relue s'il n'y en a pas",
    () async {
      final remote = FakeRemote(null);
      final launcher = FakeLauncher();
      final repository = SupportRepositoryImpl(launcher, remote);
      expect(
        await repository.open(SupportChannel.phone),
        const ErrorResult<void>(NetworkFailure()),
      );
      expect(
        await repository.readContacts(),
        const ErrorResult<SupportContacts>(NetworkFailure()),
      );
      remote.model = _full;
      await repository.open(SupportChannel.phone);
      await repository.open(SupportChannel.whatsapp);
      await repository.open(SupportChannel.email);
      expect(remote.reads, 3);
      expect(launcher.contacts, ['+2250701', '2250701', 'a@b.ci']);
    },
  );

  test(
    'client/config : la clé support est lue, les vides valent null',
    () async {
      final server = RoutedServer()
        ..on('GET client/config', {
          'support': {
            'phone': '+2250701',
            'whatsapp': null,
            'email': '  ',
            'hours': '8h-20h',
            'agency': null,
          },
        });
      final model = await ApiSupportRemoteDataSource(server.dio()).read();
      expect(model.phone, '+2250701');
      expect(model.whatsapp, isNull);
      expect(model.email, isNull);
      expect(model.hours, '8h-20h');
      await expectLater(
        ApiSupportRemoteDataSource(RoutedServer().dio()).read(),
        throwsA(isA<NetworkException>()),
      );
    },
  );

  test("la version de l'application est convertie en entité", () async {
    expect(
      await AppInfoRepositoryImpl(FakeAppInfo()).readVersion(),
      const Success<AppVersion>(AppVersion(name: '0.1.0', build: '7')),
    );
  });
}
