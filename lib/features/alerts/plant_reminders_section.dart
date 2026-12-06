import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../core/models/plant.dart';
import '../../core/models/plant_reminder.dart';
import '../../l10n/app_localizations.dart';

class PlantRemindersSection extends StatefulWidget {
  const PlantRemindersSection({
    super.key,
    required this.scope,
    this.openAddOnLoad = false,
    this.initialPlantId,
    this.initialReminderType,
    this.initialReminderTitle,
    this.initialReminderNotes,
    this.composerOnly = false,
  });

  final String scope;
  final bool openAddOnLoad;
  final String? initialPlantId;
  final PlantReminderType? initialReminderType;
  final String? initialReminderTitle;
  final String? initialReminderNotes;
  final bool composerOnly;

  @override
  State<PlantRemindersSection> createState() => _PlantRemindersSectionState();
}

class _PlantRemindersSectionState extends State<PlantRemindersSection> {
  List<Plant> _plants = [];
  List<PlantReminder> _reminders = [];
  bool _loading = true;
  bool _busy = false;
  bool _autoOpenHandled = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final services = AppServicesScope.of(context);
      final plants = services.plants.loadPlants(widget.scope);
      final reminders = services.plantReminders.loadReminders(widget.scope);

      if (!mounted) return;

      setState(() {
        _plants = plants;
        _reminders = reminders;
        _loading = false;
        _error = null;
      });

      if (widget.openAddOnLoad && !_autoOpenHandled) {
        _autoOpenHandled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _addReminder(initialPlantId: widget.initialPlantId);
          }
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context).reminderSaveFailed;
      });
    }
  }

  Future<void> _addReminder({String? initialPlantId}) async {
    if (_busy) return;

    if (_plants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSelectPlant),
        ),
      );
      if (widget.composerOnly && mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    final reminder = await showDialog<PlantReminder>(
      context: context,
      useSafeArea: true,
      builder:
          (_) => _ReminderFormDialog(
            plants: _plants,
            initialPlantId: initialPlantId,
            initialReminderType: widget.initialReminderType,
            initialReminderTitle: widget.initialReminderTitle,
            initialReminderNotes: widget.initialReminderNotes,
          ),
    );

    if (!mounted) return;

    if (reminder == null) {
      if (widget.composerOnly) {
        Navigator.of(context).pop();
      }
      return;
    }

    setState(() => _busy = true);

    var notificationPermissionGranted = false;
    var exactAlarmAllowed = false;

    try {
      final services = AppServicesScope.of(context);

      // Save first so permission denial never loses the reminder.
      await services.plantReminders.saveReminder(widget.scope, reminder);

      final alreadyAsked = services.reminderSettings
          .hasRequestedNotificationPermission(widget.scope);

      notificationPermissionGranted =
          await services.notifications.areNotificationsEnabled();

      if (!notificationPermissionGranted && !alreadyAsked) {
        await services.reminderSettings.setNotificationPermissionRequested(
          widget.scope,
        );

        notificationPermissionGranted =
            await services.notifications.requestPermission();
      } else if (!notificationPermissionGranted && alreadyAsked && mounted) {
        await _showReminderNotificationSettingsDialog();

        notificationPermissionGranted =
            await services.notifications.areNotificationsEnabled();
      }

      if (notificationPermissionGranted) {
        await services.reminderSettings.setRemindersEnabled(widget.scope, true);

        exactAlarmAllowed =
            await services.notifications.canScheduleExactNotifications();

        if (!exactAlarmAllowed && mounted) {
          final openSettings = await _showReminderExactAlarmDialog();

          if (openSettings) {
            await services.notifications.requestExactAlarmsPermission();

            exactAlarmAllowed =
                await services.notifications.canScheduleExactNotifications();
          }
        }

        // The notification service uses inexact scheduling if exact access
        // is unavailable.
        await services.notifications.scheduleReminder(reminder);
      }

      if (!mounted) return;

      await _load();

      if (!mounted) return;

      final l10n = AppLocalizations.of(context);
      final message =
          !notificationPermissionGranted
              ? l10n.reminderSavedNotificationsDisabled
              : !exactAlarmAllowed
              ? l10n.reminderSavedExactAlarmDisabled
              : l10n.reminderSaved;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error, stackTrace) {
      debugPrint('PLANTPULSE_REMINDER: Save or scheduling failed: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      await _load();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).reminderNotificationSetupFailed,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (widget.composerOnly) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Future<bool> _showReminderExactAlarmDialog() async {
    final l10n = AppLocalizations.of(context);

    final result = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.reminderExactAlarmTitle),
            content: Text(l10n.reminderExactAlarmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.reminderNotNow),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.openSettings),
              ),
            ],
          ),
    );

    return result ?? false;
  }

  Future<void> _showReminderNotificationSettingsDialog() async {
    final l10n = AppLocalizations.of(context);

    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.reminderNotificationPermissionTitle),
            content: Text(l10n.reminderNotificationPermissionMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.reminderCancel),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  openAppSettings();
                },
                child: Text(l10n.openSettings),
              ),
            ],
          ),
    );
  }

  Future<void> _editReminder(PlantReminder reminder) async {
    if (_busy || reminder.isCompleted) return;

    final updated = await showDialog<PlantReminder>(
      context: context,
      useSafeArea: true,
      builder:
          (_) =>
              _ReminderFormDialog(plants: _plants, initialReminder: reminder),
    );

    if (updated == null || !mounted) return;

    setState(() => _busy = true);

    try {
      final services = AppServicesScope.of(context);

      // Save using the original ID. The repository updates the existing record.
      await services.plantReminders.saveReminder(widget.scope, updated);

      // Replace the old scheduled notification with the edited one.
      try {
        await services.notifications.cancelReminder(reminder.id);

        if (services.reminderSettings.areRemindersEnabled(widget.scope) &&
            await services.notifications.areNotificationsEnabled()) {
          await services.notifications.scheduleReminder(updated);
        }
      } catch (error) {
        debugPrint(
          'PLANTPULSE_REMINDER: Updated reminder scheduling failed: $error',
        );
      }

      if (!mounted) return;

      await _load();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Localizations.localeOf(context).languageCode == 'ur'
                ? 'یاد دہانی اپ ڈیٹ ہو گئی ہے۔'
                : 'Reminder updated.',
          ),
        ),
      );
    } catch (error) {
      debugPrint('PLANTPULSE_REMINDER: Edit failed: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSaveFailed),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _completeReminder(PlantReminder reminder) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final services = AppServicesScope.of(context);

      final updated = reminder.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );

      await services.plantReminders.saveReminder(widget.scope, updated);

      try {
        await services.notifications.cancelReminder(reminder.id);
      } catch (_) {
        // Local completion remains successful.
      }

      await _load();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSaveFailed),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePauseReminder(PlantReminder reminder) async {
    if (_busy || !reminder.isRecurring || reminder.isCompleted) return;

    setState(() => _busy = true);

    try {
      final services = AppServicesScope.of(context);
      final updated = reminder.copyWith(isPaused: !reminder.isPaused);

      await services.plantReminders.saveReminder(widget.scope, updated);

      try {
        if (updated.isPaused) {
          await services.notifications.cancelReminder(reminder.id);
        } else if (services.reminderSettings.areRemindersEnabled(
              widget.scope,
            ) &&
            await services.notifications.areNotificationsEnabled()) {
          await services.notifications.scheduleReminder(updated);
        }
      } catch (error) {
        debugPrint(
          'PLANTPULSE_REMINDER: Pause/resume scheduling failed: $error',
        );
      }

      if (!mounted) return;
      await _load();

      if (!mounted) return;

      final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.isPaused
                ? (isUrdu ? 'یاد دہانی روک دی گئی ہے۔' : 'Reminder paused.')
                : (isUrdu
                    ? 'یاد دہانی دوبارہ شروع ہو گئی ہے۔'
                    : 'Reminder resumed.'),
          ),
        ),
      );
    } catch (error) {
      debugPrint('PLANTPULSE_REMINDER: Pause/resume failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSaveFailed),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteReminder(PlantReminder reminder) async {
    if (_busy) return;

    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.reminderDelete),
            content: Text('${reminder.title} · ${reminder.plantName}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.reminderCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.reminderDelete),
              ),
            ],
          ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);

    try {
      final services = AppServicesScope.of(context);

      await services.plantReminders.deleteReminder(widget.scope, reminder.id);

      try {
        await services.notifications.cancelReminder(reminder.id);
      } catch (_) {
        // Local deletion remains successful.
      }

      await _load();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.reminderSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _typeLabel(PlantReminderType type, AppLocalizations l10n) {
    switch (type) {
      case PlantReminderType.watering:
        return l10n.reminderWatering;
      case PlantReminderType.treatment:
        return l10n.reminderTreatment;
      case PlantReminderType.checkup:
        return l10n.reminderCheckup;
      case PlantReminderType.followUp:
        return l10n.reminderFollowUp;
    }
  }

  IconData _typeIcon(PlantReminderType type) {
    switch (type) {
      case PlantReminderType.watering:
        return Icons.water_drop_outlined;
      case PlantReminderType.treatment:
        return Icons.medication_outlined;
      case PlantReminderType.checkup:
        return Icons.health_and_safety_outlined;
      case PlantReminderType.followUp:
        return Icons.event_repeat_rounded;
    }
  }

  String _formatDate(DateTime value, AppLocalizations l10n) {
    final date = value.toLocal();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? l10n.alertsPm : l10n.alertsAm;

    return '${date.day}/${date.month}/${date.year} · $hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.composerOnly) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    final pending = _reminders.where((item) => !item.isCompleted).toList();
    final completed = _reminders.where((item) => item.isCompleted).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final title = Text(
              l10n.remindersTitle,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            );

            final addButton = FilledButton.icon(
              onPressed: _busy ? null : _addReminder,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(l10n.addReminder),
            );

            if (constraints.maxWidth < 380) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 8), addButton],
              );
            }

            return Row(children: [Expanded(child: title), addButton]);
          },
        ),
        const SizedBox(height: 5),
        Text(
          l10n.remindersSubtitle,
          style: const TextStyle(color: PlantPulseColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 14),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_error != null)
          _emptyMessage(Icons.error_outline_rounded, _error!)
        else if (_reminders.isEmpty)
          _emptyMessage(Icons.notifications_none_rounded, l10n.noReminders)
        else ...[
          if (pending.isNotEmpty) ...[
            _sectionHeading(l10n.reminderPending, pending.length),
            const SizedBox(height: 9),
            ...pending.map((reminder) => _reminderCard(reminder, l10n)),
          ],
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 14),
            _sectionHeading(l10n.reminderHistory, completed.length),
            const SizedBox(height: 9),
            ...completed.map((reminder) => _reminderCard(reminder, l10n)),
          ],
        ],
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  Widget _sectionHeading(String title, int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          count.toString(),
          style: const TextStyle(
            color: PlantPulseColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _emptyMessage(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PlantPulseColors.cream,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: PlantPulseColors.green),
          const SizedBox(height: 9),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _reminderCard(PlantReminder reminder, AppLocalizations l10n) {
    final completed = reminder.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color:
                    completed
                        ? PlantPulseColors.successBg
                        : PlantPulseColors.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _typeIcon(reminder.type),
                color: PlantPulseColors.green,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    reminder.plantName,
                    style: const TextStyle(
                      color: PlantPulseColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${_typeLabel(reminder.type, l10n)} · ${_formatDate(reminder.scheduledAt, l10n)}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  if (reminder.isRecurring) ...[
                    const SizedBox(height: 5),
                    Text(
                      reminder.repeatFrequency == PlantReminderFrequency.daily
                          ? (Localizations.localeOf(context).languageCode ==
                                  'ur'
                              ? 'روزانہ یاد دہانی'
                              : 'Repeats daily')
                          : (Localizations.localeOf(context).languageCode ==
                                  'ur'
                              ? 'منتخب دنوں میں یاد دہانی'
                              : 'Repeats: ${reminder.repeatDays.map((day) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1]).join(', ')}'),
                      style: const TextStyle(
                        color: PlantPulseColors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (reminder.isPaused) ...[
                    const SizedBox(height: 5),
                    Text(
                      Localizations.localeOf(context).languageCode == 'ur'
                          ? 'روک دی گئی'
                          : 'Paused',
                      style: const TextStyle(
                        color: PlantPulseColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  if (reminder.notes.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      reminder.notes,
                      style: const TextStyle(
                        color: PlantPulseColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (completed) ...[
                    const SizedBox(height: 5),
                    Text(
                      l10n.reminderCompleted,
                      style: const TextStyle(
                        color: PlantPulseColors.green,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!completed) ...[
                  if (reminder.isRecurring)
                    IconButton(
                      tooltip:
                          reminder.isPaused
                              ? 'Resume reminder'
                              : 'Pause reminder',
                      onPressed:
                          _busy ? null : () => _togglePauseReminder(reminder),
                      icon: Icon(
                        reminder.isPaused
                            ? Icons.play_circle_outline_rounded
                            : Icons.pause_circle_outline_rounded,
                        color: PlantPulseColors.green,
                      ),
                    ),
                  IconButton(
                    tooltip:
                        Localizations.localeOf(context).languageCode == 'ur'
                            ? 'ترمیم کریں'
                            : 'Edit reminder',
                    onPressed: _busy ? null : () => _editReminder(reminder),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: PlantPulseColors.green,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.reminderComplete,
                    onPressed: _busy ? null : () => _completeReminder(reminder),
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: PlantPulseColors.green,
                    ),
                  ),
                ],
                IconButton(
                  tooltip: l10n.reminderDelete,
                  onPressed: _busy ? null : () => _deleteReminder(reminder),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: PlantPulseColors.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderFormDialog extends StatefulWidget {
  const _ReminderFormDialog({
    required this.plants,
    this.initialReminder,
    this.initialPlantId,
    this.initialReminderType,
    this.initialReminderTitle,
    this.initialReminderNotes,
  });

  final List<Plant> plants;
  final PlantReminder? initialReminder;
  final String? initialPlantId;
  final PlantReminderType? initialReminderType;
  final String? initialReminderTitle;
  final String? initialReminderNotes;

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _scrollController = ScrollController();

  String? _plantId;
  PlantReminderType _type = PlantReminderType.watering;
  PlantReminderFrequency _frequency = PlantReminderFrequency.none;
  final Set<int> _repeatDays = {};
  late DateTime _date;
  late TimeOfDay _time;

  bool get _isEditing => widget.initialReminder != null;

  @override
  void initState() {
    super.initState();

    final existing = widget.initialReminder;

    if (existing != null) {
      _plantId =
          widget.plants.any((plant) => plant.id == existing.plantId)
              ? existing.plantId
              : null;
      _type = existing.type;
      _frequency = existing.repeatFrequency;
      _repeatDays.addAll(existing.repeatDays);
      _titleController.text = existing.title;
      _notesController.text = existing.notes;

      final scheduled = existing.scheduledAt.toLocal();
      _date = DateTime(scheduled.year, scheduled.month, scheduled.day);
      _time = TimeOfDay(hour: scheduled.hour, minute: scheduled.minute);
    } else {
      _plantId =
          widget.plants.any((plant) => plant.id == widget.initialPlantId)
              ? widget.initialPlantId
              : null;

      _type = widget.initialReminderType ?? PlantReminderType.watering;
      _titleController.text = widget.initialReminderTitle ?? '';
      _notesController.text = widget.initialReminderNotes ?? '';

      final now = DateTime.now();
      _date = DateTime(now.year, now.month, now.day);

      // Default to a time shortly ahead so today's reminder can be saved.
      final suggestedTime = now.add(const Duration(minutes: 5));
      _time = TimeOfDay(hour: suggestedTime.hour, minute: suggestedTime.minute);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _typeLabel(PlantReminderType type, AppLocalizations l10n) {
    switch (type) {
      case PlantReminderType.watering:
        return l10n.reminderWatering;
      case PlantReminderType.treatment:
        return l10n.reminderTreatment;
      case PlantReminderType.checkup:
        return l10n.reminderCheckup;
      case PlantReminderType.followUp:
        return l10n.reminderFollowUp;
    }
  }

  Future<void> _chooseDate() async {
    FocusScope.of(context).unfocus();

    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day);

    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(firstDate) ? firstDate : _date,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (!mounted || selected == null) return;

    setState(() => _date = selected);
  }

  Future<void> _chooseTime() async {
    FocusScope.of(context).unfocus();

    final selected = await showTimePicker(context: context, initialTime: _time);

    if (!mounted || selected == null) return;

    setState(() => _time = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final matchingPlants = widget.plants.where((item) => item.id == _plantId);

    if (matchingPlants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSelectPlant),
        ),
      );
      return;
    }

    final plant = matchingPlants.first;

    final scheduledAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    if (_frequency == PlantReminderFrequency.weekly && _repeatDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Localizations.localeOf(context).languageCode == 'ur'
                ? 'کم از کم ایک دن منتخب کریں۔'
                : 'Select at least one day for a weekly reminder.',
          ),
        ),
      );
      return;
    }

    if (_frequency != PlantReminderFrequency.weekly &&
        !scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).reminderPastDate)),
      );
      return;
    }

    final recurrenceDays =
        _frequency == PlantReminderFrequency.weekly
            ? (_repeatDays.toList()..sort())
            : <int>[];

    final now = DateTime.now();
    final existing = widget.initialReminder;

    final reminder =
        existing == null
            ? PlantReminder(
              id: now.microsecondsSinceEpoch.toString(),
              plantId: plant.id,
              plantName: plant.name,
              type: _type,
              title: _titleController.text.trim(),
              notes: _notesController.text.trim(),
              scheduledAt: scheduledAt,
              createdAt: now,
              repeatFrequency: _frequency,
              repeatDays: recurrenceDays,
            )
            : existing.copyWith(
              plantId: plant.id,
              plantName: plant.name,
              type: _type,
              title: _titleController.text.trim(),
              notes: _notesController.text.trim(),
              scheduledAt: scheduledAt,
              repeatFrequency: _frequency,
              repeatDays: recurrenceDays,
              isPaused: false,
            );

    Navigator.pop(context, reminder);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    final dialogTitle =
        _isEditing
            ? (isUrdu ? 'یاد دہانی میں ترمیم' : 'Edit reminder')
            : l10n.addReminder;

    return AlertDialog(
      scrollable: true,
      title: Text(dialogTitle),
      content: SizedBox(
        width: 420,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.55,
          ),
          child: SingleChildScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 12),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _plantId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.reminderPlant),
                    items:
                        widget.plants
                            .map(
                              (plant) => DropdownMenuItem(
                                value: plant.id,
                                child: Text(
                                  plant.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) => setState(() => _plantId = value),
                    validator:
                        (value) =>
                            value == null ? l10n.reminderSelectPlant : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PlantReminderType>(
                    initialValue: _type,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.reminderType),
                    items:
                        PlantReminderType.values
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(_typeLabel(type, l10n)),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _type = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PlantReminderFrequency>(
                    initialValue: _frequency,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'دہرائیں' : 'Repeat',
                    ),
                    items: [
                      DropdownMenuItem(
                        value: PlantReminderFrequency.none,
                        child: Text(isUrdu ? 'صرف ایک بار' : 'One time'),
                      ),
                      DropdownMenuItem(
                        value: PlantReminderFrequency.daily,
                        child: Text(isUrdu ? 'روزانہ' : 'Daily'),
                      ),
                      DropdownMenuItem(
                        value: PlantReminderFrequency.weekly,
                        child: Text(isUrdu ? 'ہفتہ وار' : 'Weekly'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _frequency = value;
                          if (value != PlantReminderFrequency.weekly) {
                            _repeatDays.clear();
                          }
                        });
                      }
                    },
                  ),
                  if (_frequency == PlantReminderFrequency.weekly) ...[
                    const SizedBox(height: 12),
                    Text(
                      isUrdu ? 'ہفتے کے دن منتخب کریں' : 'Repeat on',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: List.generate(7, (index) {
                        const englishDays = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        const urduDays = [
                          'پیر',
                          'منگل',
                          'بدھ',
                          'جمعرات',
                          'جمعہ',
                          'ہفتہ',
                          'اتوار',
                        ];
                        final day = index + 1;

                        return FilterChip(
                          label: Text(
                            isUrdu ? urduDays[index] : englishDays[index],
                          ),
                          selected: _repeatDays.contains(day),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _repeatDays.add(day);
                              } else {
                                _repeatDays.remove(day);
                              }
                            });
                          },
                        );
                      }),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 80,
                    scrollPadding: const EdgeInsets.only(bottom: 120),
                    decoration: InputDecoration(labelText: l10n.reminderTitle),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.reminderTitle;
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    maxLength: 300,
                    scrollPadding: const EdgeInsets.only(bottom: 120),
                    decoration: InputDecoration(labelText: l10n.reminderNotes),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _chooseDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      '${l10n.reminderDate}: ${_date.day}/${_date.month}/${_date.year}',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _chooseTime,
                    icon: const Icon(Icons.access_time_rounded),
                    label: Text(
                      '${l10n.reminderTime}: ${_time.format(context)}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.reminderCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.saveReminder)),
      ],
    );
  }
}
