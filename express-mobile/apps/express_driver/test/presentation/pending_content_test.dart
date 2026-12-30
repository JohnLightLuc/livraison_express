import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:express_driver/domain/entities/auth/document_kind.dart';
import 'package:express_driver/domain/entities/auth/document_status.dart';
import 'package:express_driver/domain/entities/auth/driver_document.dart';
import 'package:express_driver/l10n/generated/app_localizations.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_bloc.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_event.dart';
import 'package:express_driver/presentation/auth/bloc/replace_document_state.dart';
import 'package:express_driver/presentation/auth/widgets/pending_content.dart';
import 'package:express_driver/presentation/auth/widgets/pending_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class MockReplaceDocumentBloc
    extends MockBloc<ReplaceDocumentEvent, ReplaceDocumentState>
    implements ReplaceDocumentBloc {}

void main() {
  Future<void> pump(WidgetTester tester, List<DriverDocument> rejected) async {
    final bloc = MockReplaceDocumentBloc();
    whenListen(
      bloc,
      const Stream<ReplaceDocumentState>.empty(),
      initialState: const ReplaceDocumentState(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: BlocProvider<ReplaceDocumentBloc>.value(
              value: bloc,
              child: SingleChildScrollView(
                child: PendingContent(rejected: rejected),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('aucun refus : étapes de la validation', (tester) async {
    await pump(tester, const []);
    expect(find.byType(PendingSteps), findsOneWidget);
    expect(find.text('Envoyer ce document'), findsNothing);
  });

  testWidgets('document refusé : nom, motif et renvoi', (tester) async {
    await pump(tester, const [
      DriverDocument(
        kind: DocumentKind.license,
        status: DocumentStatus.rejected,
        rejectionReason: 'Photo floue',
      ),
    ]);
    expect(find.text('Permis de conduire'), findsOneWidget);
    expect(find.text('Motif du refus : Photo floue'), findsOneWidget);
    expect(find.text('Envoyer ce document'), findsOneWidget);
    expect(find.byType(PendingSteps), findsNothing);
  });
}
