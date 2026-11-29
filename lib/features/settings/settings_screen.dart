import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _remindersEnabled = false;
  bool _loading = true;
  bool _updating = false;

  String get _scope {
    try {
      if (Firebase.apps.isEmpty) return 'guest';
      return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    } catch (_) {
      return 'guest';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _loadReminderSettings();
    }
  }

  Future<void> _loadReminderSettings() async {
    final services = AppServicesScope.of(context);

    final savedEnabled =
        services.reminderSettings.areRemindersEnabled(_scope);

    if (!mounted) return;

    setState(() {
      _remindersEnabled = savedEnabled;
      _loading = false;
    });
  }

  Future<void> _toggleReminders(bool enable) async {
    if (_updating) return;

    final services = AppServicesScope.of(context);
    final strings = AppLocalizations.of(context);

    setState(() => _updating = true);

    try {
      if (enable) {
        var permissionGranted =
            await services.notifications.areNotificationsEnabled();

        if (!permissionGranted) {
          final alreadyAsked = services.reminderSettings
              .hasRequestedNotificationPermission(_scope);

          if (alreadyAsked) {
            if (mounted) {
              await _showNotificationSettingsDialog(strings);
            }
          } else {
            await services.reminderSettings.setNotificationPermissionRequested(
              _scope,
            );

            permissionGranted =
                await services.notifications.requestPermission();
          }
        }

        if (!permissionGranted) {
          if (mounted &&
              !services.reminderSettings.hasRequestedNotificationPermission(
                _scope,
              )) {
            await services.reminderSettings.setNotificationPermissionRequested(
              _scope,
            );
          }

          if (mounted) {
            await _showNotificationSettingsDialog(strings);
          }

          return;
        }

        final reminders = services.plantReminders.loadReminders(_scope);

        final now = DateTime.now();

        for (final reminder in reminders) {
          if (!reminder.isCompleted && reminder.scheduledAt.isAfter(now)) {
            await services.notifications.scheduleReminder(reminder);
          }
        }

        await services.reminderSettings.setRemindersEnabled(_scope, true);

        if (!mounted) return;

        setState(() => _remindersEnabled = true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.reminderNotificationsEnabled)),
        );
      } else {
        final reminders = services.plantReminders.loadReminders(_scope);

        for (final reminder in reminders) {
          await services.notifications.cancelReminder(reminder.id);
        }

        await services.reminderSettings.setRemindersEnabled(_scope, false);

        if (!mounted) return;

        setState(() => _remindersEnabled = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.reminderNotificationsDisabled)),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.reminderPermissionDenied)));
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  Future<void> _showNotificationSettingsDialog(AppLocalizations strings) async {
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(strings.reminderSettingsTitle),
            content: Text(strings.reminderPermissionDenied),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(strings.cancel),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  openAppSettings();
                },
                child: Text(strings.openSettings),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final localeScope = AppLocaleScope.of(context);
    final currentLanguage = localeScope.locale.languageCode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(strings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _Heading(strings.security),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.fingerprint_rounded),
                  title: Text(strings.biometricLock),
                  subtitle: Text(strings.protectDevice),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.devices_other_rounded),
                  title: Text(strings.activeSessions),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: Text(strings.signInSecurity),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Heading(strings.privacy),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: Text(strings.cameraPermissions),
                  subtitle: Text(strings.cameraPermissionDescription),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.insights_outlined),
                  title: Text(strings.optionalAnalytics),
                  subtitle: Text(strings.analyticsDescription),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: Text(strings.exportInspectionLogs),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Heading(strings.aiOffline),
          Card(
            child: ListTile(
              leading: const Icon(Icons.model_training_outlined),
              title: Text(strings.modelInformation),
              subtitle: Text(strings.diagnosticModelSubtitle),
            ),
          ),
          const SizedBox(height: 18),
          _Heading(strings.app),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: Text(strings.notifications),
                  subtitle: Text(strings.reminderNotificationsSubtitle),
                  trailing:
                      _loading
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Switch(
                            value: _remindersEnabled,
                            onChanged: _updating ? null : _toggleReminders,
                          ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(strings.language),
                  trailing: DropdownButton<String>(
                    value: currentLanguage,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(strings.english),
                      ),
                      DropdownMenuItem(value: 'ur', child: Text(strings.urdu)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        localeScope.setLocale(Locale(value));
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.straighten_rounded),
                  title: Text(strings.units),
                  trailing: Text(strings.metric),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Heading(strings.dangerZone),
          Card(
            color: PlantPulseColors.dangerBg,
            child: ListTile(
              leading: const Icon(
                Icons.delete_forever_outlined,
                color: PlantPulseColors.danger,
              ),
              title: Text(
                strings.deleteAccount,
                style: const TextStyle(
                  color: PlantPulseColors.danger,
                  fontWeight: FontWeight.w900,
                ),
              ),
              subtitle: Text(strings.deleteAccountDescription),
              trailing: const Icon(
                Icons.info_outline_rounded,
                color: PlantPulseColors.danger,
              ),
              onTap: () => _showDeleteInformation(context, strings),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteInformation(
    BuildContext context,
    AppLocalizations strings,
  ) async {
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(strings.deleteAccountConfirmation),
            content: Text(strings.deleteAccountPlaceholder),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(strings.cancel),
              ),
            ],
          ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: PlantPulseColors.muted,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.3,
        ),
      ),
    );
  }
}


