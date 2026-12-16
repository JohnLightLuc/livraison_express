import 'package:core/core.dart';
import 'package:express_client/data/datasources/support/support_launcher.dart';
import 'package:express_client/data/local/app_info_source.dart';
import 'package:express_client/data/repositories/app_info_repository_impl.dart';
import 'package:express_client/data/repositories/support_repository_impl.dart';
import 'package:express_client/domain/entities/settings/app_version.dart';
import 'package:express_client/domain/entities/support/support_channel.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLauncher implements SupportLauncher {
  FakeLauncher({this.opens = true, this.throws = false});

  final bool opens;
  final bool throws;

  @override
  Future<bool> launch(SupportChannel channel) async {
    if (throws) throw StateError('boom');
    return opens;
  }
}

class FakeAppInfo implements AppInfoSource {
  @override
  Future<({String version, String build})> read() async =>
      (version: '0.1.0', build: '7');
}

void main() {
  test('contact : réussi, aucune application, erreur inattendue', () async {
    expect(
      await SupportRepositoryImpl(FakeLauncher()).open(SupportChannel.phone),
      const Success<void>(null),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(opens: false),
      ).open(SupportChannel.email),
      const ErrorResult<void>(NotFoundFailure()),
    );
    expect(
      await SupportRepositoryImpl(
        FakeLauncher(throws: true),
      ).open(SupportChannel.whatsapp),
      const ErrorResult<void>(UnknownFailure()),
    );
  });

  test("la version de l'application est convertie en entité", () async {
    expect(
      await AppInfoRepositoryImpl(FakeAppInfo()).readVersion(),
      const Success<AppVersion>(AppVersion(name: '0.1.0', build: '7')),
    );
  });
}
