import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../core/models/plant.dart';
import '../../core/models/plant_reminder.dart';
import '../../l10n/app_localizations.dart';

class PlantRemindersSection extends StatefulWidget {
  const PlantRemindersSection({super.key, required this.scope});

  final String scope;

  @override
  State<PlantRemindersSection> createState() =>
      _PlantRemindersSectionState();
}

class _PlantRemindersSectionState extends State<PlantRemindersSection> {
  List<Plant> _plants = [];
  List<PlantReminder> _reminders = [];
  bool _loading = true;
  bool _busy = false;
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context).reminderSaveFailed;
      });
    }
  }

  Future<void> _addReminder() async {
    if (_busy) return;

    if (_plants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderSelectPlant),
        ),
      );
      return;
    }

    final reminder = await showDialog<PlantReminder>(
      context: context,
      builder: (_) => _ReminderFormDialog(plants: _plants),
    );

    if (reminder == null || !mounted) return;

    setState(() => _busy = true);

    try {
      final services = AppServicesScope.of(context);

      await services.plantReminders.saveReminder(widget.scope, reminder);

      // Notifications are scheduled only if the user enabled them
      // and Android currently allows notifications.
      if (services.reminderSettings.areRemindersEnabled(widget.scope)) {
        try {
          final allowed =
              await services.notifications.areNotificationsEnabled();

          if (allowed) {
            await services.notifications.scheduleReminder(reminder);
          }
        } catch (_) {
          // Keep the locally saved reminder even if scheduling fails.
        }
      }

      if (!mounted) return;

      await _load();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).reminderSaved)),
      );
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

      // Notification cancellation is best-effort.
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
  Future<void> _deleteReminder(PlantReminder reminder) async {
    if (_busy) return;

    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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

      await services.plantReminders.deleteReminder(
        widget.scope,
        reminder.id,
      );

      // Notification cancellation is best-effort.
      try {
        await services.notifications.cancelReminder(reminder.id);
      } catch (_) {
        // Local deletion remains successful.
      }

      await _load();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reminderSaveFailed)),
      );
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
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            );

            final addButton = FilledButton.icon(
              onPressed: _busy ? null : _addReminder,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(l10n.addReminder),
            );

            if (constraints.maxWidth < 380) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  const SizedBox(height: 8),
                  addButton,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: title),
                addButton,
              ],
            );
          },
        ),
        const SizedBox(height: 5),
        Text(
          l10n.remindersSubtitle,
          style: const TextStyle(
            color: PlantPulseColors.muted,
            fontSize: 13,
          ),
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
          _emptyMessage(
            Icons.error_outline_rounded,
            _error!,
          )
        else if (_reminders.isEmpty)
          _emptyMessage(
            Icons.notifications_none_rounded,
            l10n.noReminders,
          )
        else ...[
          if (pending.isNotEmpty) ...[
            _sectionHeading(l10n.reminderPending, pending.length),
            const SizedBox(height: 9),
            ...pending.map(
              (reminder) => _reminderCard(reminder, l10n),
            ),
          ],
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 14),
            _sectionHeading(l10n.reminderHistory, completed.length),
            const SizedBox(height: 9),
            ...completed.map(
              (reminder) => _reminderCard(reminder, l10n),
            ),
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

  Widget _reminderCard(
    PlantReminder reminder,
    AppLocalizations l10n,
  ) {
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
                color: completed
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
              children: [
                if (!completed)
                  IconButton(
                    tooltip: l10n.reminderComplete,
                    onPressed:
                        _busy ? null : () => _completeReminder(reminder),
                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: PlantPulseColors.green,
                    ),
                  ),
                IconButton(
                  tooltip: l10n.reminderDelete,
                  onPressed:
                      _busy ? null : () => _deleteReminder(reminder),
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
  const _ReminderFormDialog({required this.plants});

  final List<Plant> plants;

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  String? _plantId;
  PlantReminderType _type = PlantReminderType.watering;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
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
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day);

    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(firstDate) ? firstDate : _date,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() => _date = selected);
    }
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time,
    );

    if (selected != null) {
      setState(() => _time = selected);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final plant = widget.plants.where((item) => item.id == _plantId).first;
    final scheduledAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    if (!scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).reminderPastDate),
        ),
      );
      return;
    }

    final now = DateTime.now();

    Navigator.pop(
      context,
      PlantReminder(
        id: now.microsecondsSinceEpoch.toString(),
        plantId: plant.id,
        plantName: plant.name,
        type: _type,
        title: _titleController.text.trim(),
        notes: _notesController.text.trim(),
        scheduledAt: scheduledAt,
        createdAt: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.addReminder),
      content: SingleChildScrollView(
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
                items: widget.plants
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
                validator: (value) =>
                    value == null ? l10n.reminderSelectPlant : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PlantReminderType>(
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.reminderType),
                items: PlantReminderType.values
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
              TextFormField(
                controller: _titleController,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l10n.reminderTitle,
                ),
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
                decoration: InputDecoration(
                  labelText: l10n.reminderNotes,
                ),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.reminderCancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(l10n.saveReminder),
        ),
      ],
    );
  }
}


