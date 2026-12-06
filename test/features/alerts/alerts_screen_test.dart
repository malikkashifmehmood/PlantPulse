import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plantpulse/app/app.dart';
import 'package:plantpulse/core/app_services.dart';
import 'package:plantpulse/core/models/plant_diagnosis.dart';
import 'package:plantpulse/features/alerts/alerts_screen.dart';
import 'package:plantpulse/features/alerts/plant_reminders_section.dart';
import 'package:plantpulse/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppServices services;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    services = await AppServices.create();
  });

  PlantDiagnosis createDiagnosis() {
    return PlantDiagnosis(
      id: 'diagnosis-1',
      plantId: 'plant-1',
      plantName: 'Tomato Roma',
      species: 'Tomato',
      result: 'Early Blight',
      confidence: 0.92,
      symptoms: const ['Brown spots'],
      createdAt: DateTime.utc(2026, 11, 14),
    );
  }

  Future<void> openAlerts(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      AppServicesScope(
        services: services,
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AlertsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('AlertsScreen', () {
    testWidgets('displays the localized Alerts heading', (tester) async {
      await openAlerts(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(find.text(l10n.alertsTitle), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('displays plant reminders instead of inspection summaries',
        (tester) async {
      await openAlerts(tester);

      expect(find.byType(PlantRemindersSection), findsOneWidget);

      expect(find.textContaining('Needs attention ('), findsNothing);
      expect(find.textContaining('Recent inspections ('), findsNothing);
      expect(find.text('View complete scan history'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('does not display saved diagnosis results', (tester) async {
      await services.diagnoses.saveDiagnosis(
        'guest',
        createDiagnosis(),
      );

      await openAlerts(tester);

      expect(find.text('Tomato Roma'), findsNothing);
      expect(find.text('Early Blight'), findsNothing);
      expect(find.byType(PlantRemindersSection), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders on a narrow Urdu screen without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await openAlerts(tester, locale: const Locale('ur'));

      expect(find.byType(PlantRemindersSection), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}