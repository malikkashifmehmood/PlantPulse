import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../core/storage/storage_keys.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _remindersEnabled = false;
  bool _loading = true;
  bool _updating = false;
  bool _accountActionInProgress = false;

  FirebaseAuth? get _auth {
    if (Firebase.apps.isEmpty) return null;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  String get _scope => _auth?.currentUser?.uid ?? 'guest';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _loadReminderSettings();
  }

  Future<void> _loadReminderSettings() async {
    final services = AppServicesScope.of(context);
    final savedEnabled = services.reminderSettings.areRemindersEnabled(_scope);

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
            return;
          } else {
            await services.reminderSettings.setNotificationPermissionRequested(
              _scope,
            );
            permissionGranted =
                await services.notifications.requestPermission();
          }
        }

        if (!permissionGranted) {
          if (mounted) {
            await _showNotificationSettingsDialog(strings);
          }
          return;
        }

        var exactAllowed =
            await services.notifications.canScheduleExactNotifications();

        if (!exactAllowed && mounted) {
          final openSettings = await _showExactAlarmDialog();
          if (openSettings && mounted) {
            await services.notifications.requestExactAlarmsPermission();
            exactAllowed =
                await services.notifications.canScheduleExactNotifications();
          }
        }

        final reminders = services.plantReminders.loadReminders(_scope);
        final now = DateTime.now();

        for (final reminder in reminders) {
          if (!reminder.isCompleted &&
              !reminder.isPaused &&
              (reminder.isRecurring || reminder.scheduledAt.isAfter(now))) {
            await services.notifications.scheduleReminder(reminder);
          }
        }

        await services.reminderSettings.setRemindersEnabled(_scope, true);

        if (!mounted) return;
        setState(() => _remindersEnabled = true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exactAllowed
                  ? strings.reminderNotificationsEnabled
                  : strings.reminderEnabledExactAlarmDisabled,
            ),
          ),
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
    } catch (error, stackTrace) {
      debugPrint('PLANTPULSE_SETTINGS: Reminder update failed: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.reminderPermissionDenied)));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<bool> _showExactAlarmDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              AppLocalizations.of(dialogContext).reminderExactAlarmTitle,
            ),
            content: Text(
              AppLocalizations.of(dialogContext).reminderExactAlarmMessage,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(AppLocalizations.of(dialogContext).reminderNotNow),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(AppLocalizations.of(dialogContext).openSettings),
              ),
            ],
          ),
    );

    return result ?? false;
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

  Future<void> _signOut() async {
    if (_accountActionInProgress) return;

    final auth = _auth;
    final user = auth?.currentUser;

    if (auth == null || user == null || user.isAnonymous) {
      _showMessage('No authenticated account is currently signed in.');
      return;
    }

    setState(() => _accountActionInProgress = true);

    try {
      final services = AppServicesScope.of(context);

      // SecurityService handles Firebase sign-out and session cleanup.
      // Do not call FirebaseAuth.signOut() separately.
      await services.security.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
        (_) => false,
      );
    } catch (error) {
      debugPrint('PLANTPULSE_SETTINGS: Sign out failed: $error');
      if (mounted) {
        _showMessage('Sign out failed. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _accountActionInProgress = false);
      }
    }
  }

  Future<void> _deleteAccount() async {
    if (_accountActionInProgress) return;

    final auth = _auth;
    final user = auth?.currentUser;

    if (auth == null || user == null || user.isAnonymous) {
      _showMessage('A signed-in account is required to delete an account.');
      return;
    }

    final services = AppServicesScope.of(context);
    final email = user.email;
    final supportsEmailPassword = user.providerData.any(
      (provider) => provider.providerId == 'password',
    );

    if (email == null || email.isEmpty || !supportsEmailPassword) {
      _showMessage(
        'Account deletion currently supports email/password accounts only.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Permanently delete account?'),
            content: const Text(
              'This permanently deletes your Firebase account. '
              'Your PlantPulse data stored on this device for this account '
              'will also be deleted. This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: PlantPulseColors.danger,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Continue'),
              ),
            ],
          ),
    );

    if (confirmed != true || !mounted) return;

    final passwordController = TextEditingController();

    try {
      final password = await showDialog<String>(
        context: context,
        builder:
            (dialogContext) => AlertDialog(
              title: const Text('Confirm your identity'),
              content: TextField(
                controller: passwordController,
                obscureText: true,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Account password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    Navigator.pop(dialogContext, value);
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (passwordController.text.isNotEmpty) {
                      Navigator.pop(dialogContext, passwordController.text);
                    }
                  },
                  child: const Text('Verify'),
                ),
              ],
            ),
      );

      if (password == null || password.isEmpty || !mounted) return;

      setState(() => _accountActionInProgress = true);

      // Reauthenticate before the irreversible Firebase deletion.
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);

      // Delete the Firebase account first. If this fails, local data remains.
      await user.delete();

      final uid = user.uid;
      final encodedUid = Uri.encodeComponent(uid);

      // Remove this account's session record.
      try {
        await services.security.session.endSession(uid: uid);
      } catch (error) {
        debugPrint('PLANTPULSE_SETTINGS: Session cleanup failed: $error');
      }

      // Cancel this account's scheduled reminders.
      try {
        final reminders = services.plantReminders.loadReminders(uid);
        for (final reminder in reminders) {
          try {
            await services.notifications.cancelReminder(reminder.id);
          } catch (error) {
            debugPrint(
              'PLANTPULSE_SETTINGS: Reminder cancellation failed: $error',
            );
          }
        }
      } catch (error) {
        debugPrint('PLANTPULSE_SETTINGS: Reminder cleanup failed: $error');
      }

      // Delete diagnosis records and their associated stored plant images.
      try {
        await services.diagnoses.deleteAllForHistory(uid);
      } catch (error) {
        debugPrint('PLANTPULSE_SETTINGS: Diagnosis cleanup failed: $error');
      }

      // Remove only data belonging to this UID.
      final storage = services.localStorage;

      final exactKeys = <String>[
        '${StorageKeys.cachedPlants}_$encodedUid',
        '${StorageKeys.cachedDiagnoses}_$encodedUid',
        '${StorageKeys.cachedExpertMessages}_$encodedUid',
        '${StorageKeys.cachedReminders}_$encodedUid',
        'plantpulse_reminders_enabled_$encodedUid',
        'plantpulse_notification_permission_requested_$encodedUid',
      ];

      for (final key in exactKeys) {
        try {
          await storage.remove(key);
        } catch (error) {
          debugPrint('PLANTPULSE_SETTINGS: Could not remove $key: $error');
        }
      }

      try {
        await storage.removeByPrefix(
          '${StorageKeys.cachedTreatmentPlans}_${encodedUid}_',
        );
      } catch (error) {
        debugPrint('PLANTPULSE_SETTINGS: Treatment cleanup failed: $error');
      }

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
        (_) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your account has been permanently deleted.'),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      final message = switch (error.code) {
        'wrong-password' || 'invalid-credential' =>
          'The password is incorrect. Your account was not deleted.',
        'requires-recent-login' =>
          'Please sign in again and retry account deletion.',
        'network-request-failed' =>
          'Network error. Your account was not deleted.',
        _ => error.message ?? 'Account deletion failed.',
      };

      _showMessage(message);
    } catch (error) {
      debugPrint('PLANTPULSE_SETTINGS: Account deletion failed: $error');

      if (mounted) {
        _showMessage(
          'Account deletion could not be completed. Please try again.',
        );
      }
    } finally {
      passwordController.dispose();

      if (mounted) {
        setState(() => _accountActionInProgress = false);
      }
    }
  }

  Future<void> _showDeactivationInformation() async {
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Account deactivation'),
            content: const Text(
              'Temporary account deactivation is not available yet. '
              'It requires secure account-status enforcement on a backend. '
              'Your account and data have not been changed.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final localeScope = AppLocaleScope.of(context);
    final currentLanguage = localeScope.locale.languageCode;
    final signedIn =
        _auth?.currentUser != null && !(_auth!.currentUser!.isAnonymous);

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
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Heading('Account'),
          Card(
            child: Column(
              children: [
                ListTile(
                  enabled: signedIn && !_accountActionInProgress,
                  leading: const Icon(Icons.logout_rounded),
                  title: Text(strings.profileSignOut),
                  subtitle: Text(strings.settingsSignOutDescription),
                  trailing:
                      _accountActionInProgress
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.chevron_right_rounded),
                  onTap: _signOut,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: signedIn && !_accountActionInProgress,
                  leading: const Icon(Icons.pause_circle_outline_rounded),
                  title: Text(strings.settingsDeactivateAccount),
                  subtitle: Text(strings.settingsDeactivateAccountDescription),
                  onTap: _showDeactivationInformation,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Heading(strings.dangerZone),
          Card(
            color: PlantPulseColors.dangerBg,
            child: ListTile(
              enabled: signedIn && !_accountActionInProgress,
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
              onTap: _deleteAccount,
            ),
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
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: PlantPulseColors.muted,
        ),
      ),
    );
  }
}
