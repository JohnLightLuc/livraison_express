import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:express_driver/domain/entities/recharge/deposit_number.dart';
import 'package:express_driver/domain/entities/recharge/online_recharge.dart';
import 'package:express_driver/domain/entities/recharge/payment_method.dart';
import 'package:express_driver/domain/entities/recharge/recharge_options.dart';
import 'package:express_driver/domain/entities/support/support_channel.dart';
import 'package:express_driver/domain/entities/support/support_contacts.dart';
import 'package:express_driver/l10n/generated/app_localizations.dart';
import 'package:express_driver/presentation/support/bloc/support_bloc.dart';
import 'package:express_driver/presentation/support/bloc/support_event.dart';
import 'package:express_driver/presentation/support/bloc/support_state.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_bloc.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_event.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_state.dart';
import 'package:express_driver/presentation/wallet/bloc/recharge_status.dart';
import 'package:express_driver/presentation/wallet/widgets/recharge_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRechargeBloc extends MockBloc<RechargeEvent, RechargeState>
    implements RechargeBloc {}

class MockSupportBloc extends MockBloc<SupportEvent, SupportState>
    implements SupportBloc {}

const online = OnlineRecharge(
  minimum: 500,
  maximum: 500000,
  methods: [PaymentMethod(id: 'wave', label: 'Wave')],
);
const deposits = [DepositNumber(label: 'Orange', number: '+2250700000001')];

void main() {
  late MockRechargeBloc recharge;
  late MockSupportBloc support;

  Future<void> pump(
    WidgetTester tester,
    RechargeState state, {
    SupportContacts? contacts = const SupportContacts(phone: '+2250700000000'),
  }) async {
    recharge = MockRechargeBloc();
    support = MockSupportBloc();
    whenListen(
      recharge,
      const Stream<RechargeState>.empty(),
      initialState: state,
    );
    whenListen(
      support,
      const Stream<SupportState>.empty(),
      initialState: SupportState(contacts: contacts),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<RechargeBloc>.value(value: recharge),
              BlocProvider<SupportBloc>.value(value: support),
            ],
            child: const RechargeSheet(driverCode: 'KY-4408'),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('les deux méthodes : payer, ou appeler avec son code', (
    tester,
  ) async {
    await pump(
      tester,
      const RechargeState(
        status: RechargeStatus.editing,
        options: RechargeOptions(depositNumbers: deposits, online: online),
        amount: 5000,
        methodId: 'wave',
      ),
    );
    expect(find.text("Payer dans l'application"), findsOneWidget);
    expect(find.text('KY-4408'), findsOneWidget);
    expect(find.text('07 00 00 00 01'), findsOneWidget);

    final payButton = find.widgetWithText(AppButton, 'Payer 5\u00a0000 F');
    await tester.ensureVisible(payButton);
    await tester.tap(payButton);
    verify(() => recharge.add(const RechargeSubmitted())).called(1);

    final call = find.text('Appeler le 07 00 00 00 00');
    await tester.ensureVisible(call);
    await tester.tap(call);
    verify(
      () => support.add(const SupportChannelOpened(SupportChannel.phone)),
    ).called(1);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('paiement en ligne désactivé : seul l’appel est proposé', (
    tester,
  ) async {
    await pump(
      tester,
      const RechargeState(
        status: RechargeStatus.editing,
        options: RechargeOptions(depositNumbers: []),
      ),
      contacts: null,
    );
    expect(find.text("Payer dans l'application"), findsNothing);
    expect(find.text('Recharger par appel'), findsOneWidget);
    expect(find.textContaining('Appeler le'), findsNothing);
  });

  testWidgets('attente puis réussite', (tester) async {
    await pump(tester, const RechargeState(status: RechargeStatus.waiting));
    expect(find.text('Terminez votre paiement'), findsOneWidget);
    await pump(tester, const RechargeState(status: RechargeStatus.succeeded));
    expect(find.text('Crédit rechargé'), findsOneWidget);
  });
}
