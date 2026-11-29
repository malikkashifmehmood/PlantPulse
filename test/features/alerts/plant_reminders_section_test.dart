import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plantpulse/app/app.dart';
import 'package:plantpulse/core/app_services.dart';
import 'package:plantpulse/core/models/plant.dart';
import 'package:plantpulse/core/models/plant_reminder.dart';
import 'package:plantpulse/features/alerts/plant_reminders_section.dart';
import 'package:plantpulse/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppServices services;

  const scope = 'guest';

  final futureDate = DateTime.now().add(const Duration(days: 2));

  Plant createPlant() {
    return Plant(
      id: 'plant-1',
      name: 'Tomato Roma',
      species: 'Tomato',
      createdAt: DateTime(2026, 11, 1),
    );
  }

  PlantReminder createReminder({
    String id = 'reminder-1',
    bool completed = false,
  }) {
    return PlantReminder(
      id: id,
      plantId: 'plant-1',
      plantName: 'Tomato Roma',
      type: PlantReminderType.watering,
      title: 'Water the tomato plant',
      notes: 'Water the soil gently',
      scheduledAt: futureDate,
      createdAt: DateTime.now(),
      isCompleted: completed,
      completedAt: completed ? DateTime.now() : null,
    );
  }

  Future<void> openSection(WidgetTester tester) async {
    await tester.pumpWidget(
      AppServicesScope(
        services: services,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: PlantRemindersSection(scope: scope),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    services = await AppServices.create();
  });

  group('PlantRemindersSection', () {
    testWidgets('displays the empty reminder state', (tester) async {
      await openSection(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(find.text(l10n.remindersTitle), findsOneWidget);
      expect(find.text(l10n.noReminders), findsOneWidget);
      expect(find.text(l10n.addReminder), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('displays a saved pending reminder', (tester) async {
      await services.plants.savePlant(scope, createPlant());
      await services.plantReminders.saveReminder(
        scope,
        createReminder(),
      );

      await openSection(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(find.text('Water the tomato plant'), findsOneWidget);
      expect(find.text('Tomato Roma'), findsOneWidget);
      expect(find.text('Water the soil gently'), findsOneWidget);
      expect(find.text(l10n.reminderPending), findsOneWidget);
      expect(find.byTooltip(l10n.reminderComplete), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('displays a completed reminder separately', (tester) async {
      await services.plants.savePlant(scope, createPlant());
      await services.plantReminders.saveReminder(
        scope,
        createReminder(completed: true),
      );

      await openSection(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      expect(find.text('Water the tomato plant'), findsOneWidget);
      expect(find.text(l10n.reminderHistory), findsOneWidget);
      expect(find.text(l10n.reminderCompleted), findsOneWidget);
      expect(find.byTooltip(l10n.reminderComplete), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows a message when adding without a plant', (
      tester,
    ) async {
      await openSection(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      await tester.tap(find.text(l10n.addReminder));
      await tester.pump();

      expect(find.text(l10n.reminderSelectPlant), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('creates and locally saves a reminder', (tester) async {
      await services.plants.savePlant(scope, createPlant());

      await openSection(tester);

      final l10n = await AppLocalizations.delegate.load(
        const Locale('en'),
      );

      await tester.tap(find.text(l10n.addReminder));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text(l10n.reminderPlant));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tomato Roma').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.reminderTitle),
        'Water the tomato plant',
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, l10n.reminderNotes),
        'Water the soil gently',
      );

      await tester.tap(find.text(l10n.saveReminder));
      await tester.pumpAndSettle();

      final saved = services.plantReminders.loadReminders(scope);

      expect(saved, hasLength(1));
      expect(saved.single.title, 'Water the tomato plant');
      expect(saved.single.plantId, 'plant-1');
      expect(saved.single.notes, 'Water the soil gently');
      expect(saved.single.type, PlantReminderType.watering);
      expect(find.text('Water the tomato plant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
