import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:express_driver/domain/entities/auth/account.dart';
import 'package:express_driver/domain/usecases/auth/restore_session_use_case.dart';
import 'package:express_driver/domain/usecases/auth/sign_out_use_case.dart';
import 'package:express_driver/domain/usecases/auth/watch_session_use_case.dart';
import 'package:express_driver/presentation/session/bloc/session_bloc.dart';
import 'package:express_driver/presentation/session/bloc/session_event.dart';
import 'package:express_driver/presentation/session/bloc/session_state.dart';
import 'package:express_driver/presentation/session/bloc/session_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRestore extends Mock implements RestoreSessionUseCase {}

class MockWatch extends Mock implements WatchSessionUseCase {}

class MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late MockRestore restore;
  late MockWatch watch;
  late MockSignOut signOut;
  late StreamController<Account?> accounts;

  const account = Account(
    id: 'a',
    phone: '0708091011',
    status: AccountStatus.active,
    firstName: 'Awa',
    lastName: 'Diabaté',
  );

  setUpAll(() => registerFallbackValue(const NoParams()));
  setUp(() {
    restore = MockRestore();
    watch = MockWatch();
    signOut = MockSignOut();
    accounts = StreamController<Account?>.broadcast();
    when(
      () => restore(any()),
    ).thenAnswer((_) async => const Success<Account?>(null));
    when(() => watch()).thenAnswer((_) => accounts.stream);
    when(
      () => signOut(any()),
    ).thenAnswer((_) async => const Success<void>(null));
  });
  tearDown(() => unawaited(accounts.close()));

  blocTest<SessionBloc, SessionState>(
    'restaure puis suit les changements de compte',
    build: () => SessionBloc(restore, watch, signOut),
    act: (b) async {
      b.add(const SessionStarted());
      await Future<void>.delayed(Duration.zero);
      accounts
        ..add(null)
        ..add(account);
    },
    wait: const Duration(milliseconds: 20),
    expect: () => [
      const SessionState(status: SessionStatus.signedOut),
      const SessionState(status: SessionStatus.signedIn, account: account),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'la déconnexion appelle le use case',
    build: () => SessionBloc(restore, watch, signOut),
    wait: const Duration(milliseconds: 20),
    act: (b) => b.add(const SessionSignOutRequested()),
    verify: (_) => verify(() => signOut(any())).called(1),
  );
}
