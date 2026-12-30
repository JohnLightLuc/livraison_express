import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/support/support_channel.dart';
import 'package:express_driver/domain/entities/support/support_contacts.dart';
import 'package:express_driver/domain/usecases/support/open_support_channel_use_case.dart';
import 'package:express_driver/domain/usecases/support/read_support_contacts_use_case.dart';
import 'package:express_driver/presentation/support/bloc/support_bloc.dart';
import 'package:express_driver/presentation/support/bloc/support_event.dart';
import 'package:express_driver/presentation/support/bloc/support_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOpen extends Mock implements OpenSupportChannelUseCase {}

class MockReadContacts extends Mock implements ReadSupportContactsUseCase {}

void main() {
  late MockOpen open;
  late MockReadContacts readContacts;

  setUpAll(() {
    registerFallbackValue(SupportChannel.phone);
    registerFallbackValue(const NoParams());
  });
  setUp(() {
    open = MockOpen();
    readContacts = MockReadContacts();
  });

  blocTest<SupportBloc, SupportState>(
    'les coordonnées du serveur sont exposées',
    build: () {
      when(() => readContacts(any())).thenAnswer(
        (_) async => const Success(SupportContacts(phone: '+2250701')),
      );
      return SupportBloc(open, readContacts);
    },
    act: (b) => b.add(const SupportStarted()),
    expect: () => const [
      SupportState(contacts: SupportContacts(phone: '+2250701')),
    ],
  );

  blocTest<SupportBloc, SupportState>(
    'ouverture réussie : aucun état émis, le moyen choisi est transmis',
    build: () {
      when(() => open(any())).thenAnswer((_) async => const Success(null));
      return SupportBloc(open, readContacts);
    },
    act: (b) => b.add(const SupportChannelOpened(SupportChannel.whatsapp)),
    expect: () => <SupportState>[],
    verify: (_) => verify(() => open(SupportChannel.whatsapp)).called(1),
  );

  blocTest<SupportBloc, SupportState>(
    "échec : la Failure est exposée et le compteur d'échecs monte",
    build: () {
      when(
        () => open(any()),
      ).thenAnswer((_) async => const ErrorResult(NotFoundFailure()));
      return SupportBloc(open, readContacts);
    },
    act: (b) => b.add(const SupportChannelOpened(SupportChannel.phone)),
    expect: () => [
      const SupportState(failure: NotFoundFailure(), failureTick: 1),
    ],
  );
}
