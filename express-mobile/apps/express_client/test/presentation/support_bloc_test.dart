import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_client/domain/entities/support/support_channel.dart';
import 'package:express_client/domain/usecases/support/open_support_channel_use_case.dart';
import 'package:express_client/presentation/support/bloc/support_bloc.dart';
import 'package:express_client/presentation/support/bloc/support_event.dart';
import 'package:express_client/presentation/support/bloc/support_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOpen extends Mock implements OpenSupportChannelUseCase {}

void main() {
  late MockOpen open;

  setUpAll(() => registerFallbackValue(SupportChannel.phone));
  setUp(() => open = MockOpen());

  blocTest<SupportBloc, SupportState>(
    'ouverture réussie : aucun état émis, le moyen choisi est transmis',
    build: () {
      when(() => open(any())).thenAnswer((_) async => const Success(null));
      return SupportBloc(open);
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
      return SupportBloc(open);
    },
    act: (b) => b.add(const SupportChannelOpened(SupportChannel.phone)),
    expect: () => [
      const SupportState(failure: NotFoundFailure(), failureTick: 1),
    ],
  );
}
