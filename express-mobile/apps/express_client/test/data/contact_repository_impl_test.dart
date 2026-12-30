import 'package:core/core.dart';
import 'package:express_client/data/datasources/contact/native_contact_picker.dart';
import 'package:express_client/data/repositories/contact_repository_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('flutter_native_contact_picker');
  const repository = ContactRepositoryImpl(NativeContactPicker());

  void answer(Object? Function() reply) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'selectPhoneNumber');
        return reply();
      });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test("le numéro choisi perd son indicatif ivoirien", () async {
    answer(
      () => {
        'fullName': 'Awa',
        'phoneNumbers': ['+225 05 00 00 00 00', '+225 07 08 09 10 11'],
        'selectedPhoneNumber': '+225 07 08 09 10 11',
      },
    );
    expect(
      await repository.pickPhone(),
      const Success<String?>('07 08 09 10 11'),
    );
  });

  test('choix abandonné, puis répertoire indisponible', () async {
    answer(() => null);
    expect(await repository.pickPhone(), const Success<String?>(null));
    answer(() => throw PlatformException(code: 'intent_error'));
    expect(
      await repository.pickPhone(),
      const ErrorResult<String?>(UnknownFailure()),
    );
  });
}
