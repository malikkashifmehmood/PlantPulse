import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/analysis/data/prediction_repository.dart';
import '../features/diagnosis/data/diagnosis_repository.dart';
import '../features/expert/data/plant_assistant_repository.dart';
import '../features/expert/data/plant_assistant_service.dart';
import '../features/plants/data/plant_repository.dart';
import '../features/reminders/data/plant_reminder_repository.dart';
import '../features/reminders/data/reminder_settings_repository.dart';
import '../features/treatment/data/treatment_progress_repository.dart';
import 'network/plantpulse_api.dart';
import 'notifications/plant_notification_service.dart';
import 'security/secure_storage_service.dart';
import 'security/security_service.dart';
import 'storage/app_preferences_repository.dart';
import 'storage/local_storage_service.dart';

class AppServices {
  AppServices._({
    required this.secureStorage,
    required this.localStorage,
    required this.preferences,
    required this.security,
    required this.plants,
    required this.diagnoses,
    required this.treatmentProgress,
    required this.plantReminders,
    required this.reminderSettings,
    required this.notifications,
    required this.plantPulseApi,
    required this.predictions,
    required this.plantAssistantRepository,
    required this.plantAssistantService,
  });

  final SecureStorageService secureStorage;
  final LocalStorageService localStorage;
  final AppPreferencesRepository preferences;
  final SecurityService security;
  final PlantRepository plants;
  final DiagnosisRepository diagnoses;
  final TreatmentProgressRepository treatmentProgress;
  final PlantReminderRepository plantReminders;
  final ReminderSettingsRepository reminderSettings;
  final PlantNotificationService notifications;
  final PlantPulseApi plantPulseApi;
  final PredictionRepository predictions;
  final PlantAssistantRepository plantAssistantRepository;
  final PlantAssistantService plantAssistantService;

  static Future<AppServices> create() async {
    final sharedPreferences = await SharedPreferences.getInstance();

    final secureStorage = SecureStorageService();
    final localStorage = LocalStorageService(sharedPreferences);
    final preferences = AppPreferencesRepository(localStorage);

    final FirebaseAuth? auth =
        Firebase.apps.isEmpty ? null : FirebaseAuth.instance;

    final security = SecurityService(auth: auth, storage: localStorage);

    final plants = PlantRepository(localStorage);
    final diagnoses = DiagnosisRepository(localStorage);
    final treatmentProgress = TreatmentProgressRepository(localStorage);
    final plantReminders = PlantReminderRepository(localStorage);
    final reminderSettings = ReminderSettingsRepository(localStorage);
    final notifications = PlantNotificationService();

    final plantPulseApi = PlantPulseApi();
    final predictions = PredictionRepository(plantPulseApi);

    final plantAssistantRepository = PlantAssistantRepository(localStorage);
    final plantAssistantService = PlantAssistantService();

    return AppServices._(
      secureStorage: secureStorage,
      localStorage: localStorage,
      preferences: preferences,
      security: security,
      plants: plants,
      diagnoses: diagnoses,
      treatmentProgress: treatmentProgress,
      plantReminders: plantReminders,
      reminderSettings: reminderSettings,
      notifications: notifications,
      plantPulseApi: plantPulseApi,
      predictions: predictions,
      plantAssistantRepository: plantAssistantRepository,
      plantAssistantService: plantAssistantService,
    );
  }

  Future<void> restoreReminders(String scope) async {
    try {
      if (!reminderSettings.areRemindersEnabled(scope)) return;

      if (!await notifications.areNotificationsEnabled()) return;

      final reminders = plantReminders.loadReminders(scope);
      final now = DateTime.now();

      for (final reminder in reminders) {
        if (reminder.isCompleted || reminder.isPaused) continue;

        // Expired one-time reminders must not be restored.
        // Recurring reminders remain valid after their original date.
        if (!reminder.isRecurring && !reminder.scheduledAt.isAfter(now)) {
          continue;
        }

        try {
          await notifications.scheduleReminder(reminder);
        } catch (error) {
          debugPrint(
            'PLANTPULSE_STARTUP: Could not restore reminder '
            '${reminder.id}: $error',
          );
        }
      }
    } catch (error, stackTrace) {
      debugPrint('PLANTPULSE_STARTUP: Reminder restoration failed: $error');
      debugPrint('$stackTrace');
    }
  }
}
