import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:express_client/domain/entities/support/support_channel.dart';
import 'package:express_client/domain/entities/support/support_contacts.dart';
import 'package:express_client/l10n/generated/app_localizations.dart';
import 'package:express_client/presentation/account/widgets/help_contact_buttons.dart';
import 'package:express_client/presentation/auth/widgets/blocked_contact_buttons.dart';
import 'package:express_client/presentation/auth/widgets/blocked_contact_card.dart';
import 'package:express_client/presentation/support/bloc/support_bloc.dart';
import 'package:express_client/presentation/support/bloc/support_event.dart';
import 'package:express_client/presentation/support/bloc/support_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSupportBloc extends MockBloc<SupportEvent, SupportState>
    implements SupportBloc {}

Future<MockSupportBloc> _pump(
  WidgetTester tester,
  SupportState state,
  Widget child,
) async {
  final bloc = MockSupportBloc();
  whenListen(bloc, const Stream<SupportState>.empty(), initialState: state);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<SupportBloc>.value(
          value: bloc,
          child: Column(children: [child]),
        ),
      ),
    ),
  );
  return bloc;
}

void main() {
  testWidgets('aide : seuls les moyens renseignés sont proposés', (
    tester,
  ) async {
    final bloc = await _pump(
      tester,
      const SupportState(contacts: SupportContacts(email: 'a@b.ci')),
      const HelpContactButtons(),
    );
    expect(find.text('Appeler le support'), findsNothing);
    expect(find.text('Écrire sur WhatsApp'), findsNothing);
    await tester.tap(find.text('Envoyer un courriel'));
    verify(
      () => bloc.add(const SupportChannelOpened(SupportChannel.email)),
    ).called(1);
  });

  testWidgets('compte bloqué : coordonnées du serveur, boutons filtrés', (
    tester,
  ) async {
    await _pump(
      tester,
      const SupportState(
        contacts: SupportContacts(
          phone: '+2250701020304',
          email: 'a@b.ci',
          hours: '8h-20h',
        ),
      ),
      const Column(children: [BlockedContactCard(), BlockedContactButtons()]),
    );
    expect(find.textContaining('07 01 02 03 04'), findsOneWidget);
    expect(find.text('a@b.ci · 8h-20h'), findsOneWidget);
    expect(find.text('Appeler'), findsOneWidget);
    expect(find.text('WhatsApp'), findsNothing);
  });

  testWidgets('compte bloqué : rien tant que les coordonnées sont inconnues', (
    tester,
  ) async {
    await _pump(tester, const SupportState(), const BlockedContactCard());
    expect(find.text('POUR EN SAVOIR PLUS, CONTACTEZ EXPRESS'), findsNothing);
  });
}
