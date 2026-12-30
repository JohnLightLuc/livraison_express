import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:express_client/l10n/generated/app_localizations.dart';
import 'package:express_client/presentation/order/bloc/order_bloc.dart';
import 'package:express_client/presentation/order/bloc/order_event.dart';
import 'package:express_client/presentation/order/bloc/order_state.dart';
import 'package:express_client/presentation/order/widgets/order_recipient_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOrderBloc extends MockBloc<OrderEvent, OrderState>
    implements OrderBloc {}

void main() {
  testWidgets(
    'le bouton ouvre le répertoire, le numéro choisi remplit le champ',
    (tester) async {
      final bloc = MockOrderBloc();
      final states = StreamController<OrderState>();
      whenListen(bloc, states.stream, initialState: const OrderState());
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<OrderBloc>.value(
              value: bloc,
              child: const OrderRecipientField(),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '05');
      verify(() => bloc.add(const OrderRecipientChanged('05'))).called(1);

      await tester.tap(find.text('Choisir dans mes contacts'));
      verify(() => bloc.add(const OrderContactRequested())).called(1);

      states.add(const OrderState(recipientPhone: '07 08 09 10 11'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '07 08 09 10 11',
      );
      await states.close();
    },
  );
}
