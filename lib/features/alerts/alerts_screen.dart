import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../core/models/plant_reminder.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/plantpulse_scaffold.dart';
import 'plant_reminders_section.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({
    super.key,
    this.openReminderComposer = false,
    this.initialPlantId,
    this.initialReminderType,
    this.initialReminderTitle,
    this.initialReminderNotes,
  });

  final bool openReminderComposer;
  final String? initialPlantId;
  final PlantReminderType? initialReminderType;
  final String? initialReminderTitle;
  final String? initialReminderNotes;

  String get _scope {
    try {
      if (Firebase.apps.isEmpty) return 'guest';
      return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    } catch (_) {
      return 'guest';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PlantPulseScaffold(
      currentIndex: 2,
      showBottomNavigation: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: l10n.alertsTitle,
              subtitle: l10n.alertsSubtitle,
            ),
            const SizedBox(height: 22),
            PlantRemindersSection(
              scope: _scope,
              openAddOnLoad: openReminderComposer,
              initialPlantId: initialPlantId,
              initialReminderType: initialReminderType,
              initialReminderTitle: initialReminderTitle,
              initialReminderNotes: initialReminderNotes,
            ),
          ],
        ),
      ),
    );
  }
}
