import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../core/models/plant.dart';
import '../../core/models/plant_diagnosis.dart';
import '../../core/models/plant_reminder.dart';
import '../../shared/widgets/plantpulse_scaffold.dart';
import '../alerts/alerts_screen.dart';
import '../plants/plants_screen.dart';
import '../scan/scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _green = Color(0xFF287344);
  static const Color _darkGreen = Color(0xFF173E27);
  static const Color _brightGreen = Color(0xFF55B85F);
  static const Color _background = Color(0xFFF2F7F0);
  static const Color _muted = Color(0xFF819184);

  String _scope = 'guest';
  bool _initialized = false;
  bool _isLoading = true;
  String? _error;

  List<Plant> _plants = [];
  List<PlantDiagnosis> _diagnoses = [];
  List<PlantReminder> _reminders = [];

  User? get _currentUser {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      _initialized = true;
      _scope = _currentUser?.uid ?? 'guest';
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
    try {
      final services = AppServicesScope.of(context);

      final plants = services.plants.loadPlants(_scope);
      final diagnoses = services.diagnoses.loadDiagnoses(_scope);
      final reminders = services.plantReminders.loadReminders(_scope);

      if (!mounted) return;

      setState(() {
        _plants = plants;
        _diagnoses = diagnoses;
        _reminders = reminders;
        _error = null;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = AppLocalizations.of(context).homeLoadError;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshDashboard() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    await _loadDashboard();
  }

  List<PlantReminder> get _todayReminders {
    final now = DateTime.now();

    final items =
        _reminders.where((item) {
            if (item.isCompleted || item.isPaused) return false;

            final isToday =
                item.scheduledAt.year == now.year &&
                item.scheduledAt.month == now.month &&
                item.scheduledAt.day == now.day;

            return isToday || item.scheduledAt.isBefore(now);
          }).toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return items.take(1).toList();
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;

    if (hour < 12) return l10n.homeMorningGreeting;
    if (hour < 17) return l10n.homeAfternoonGreeting;
    return l10n.homeEveningGreeting;
  }

  String _displayName(AppLocalizations l10n) {
    final name = _currentUser?.displayName?.trim();

    if (name != null && name.isNotEmpty) {
      return '${name.split(' ').first}!';
    }

    return l10n.homeFallbackName;
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));

    if (mounted) await _refreshDashboard();
  }

  void _openAlerts({bool composer = false}) {
    _openPage(AlertsScreen(openReminderComposer: composer));
  }

  void _openScan() => _openPage(const ScanScreen());

  void _openPlants() => _openPage(const PlantsScreen());

  Future<void> _completeReminder(PlantReminder reminder) async {
    try {
      final services = AppServicesScope.of(context);

      final updated = reminder.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );

      await services.plantReminders.saveReminder(_scope, updated);

      try {
        await services.notifications.cancelReminder(reminder.id);
      } catch (_) {
        // Completion remains saved if notification cleanup fails.
      }

      if (!mounted) return;

      await _refreshDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).homeCareComplete)),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).homeReminderUpdateFailed),
        ),
      );
    }
  }

  Future<void> _snoozeReminder(PlantReminder reminder) async {
    try {
      final services = AppServicesScope.of(context);
      final snoozedTime = DateTime.now().add(const Duration(hours: 1));
      final updated = reminder.copyWith(scheduledAt: snoozedTime);

      await services.plantReminders.saveReminder(_scope, updated);

      if (services.reminderSettings.areRemindersEnabled(_scope)) {
        try {
          if (await services.notifications.areNotificationsEnabled()) {
            await services.notifications.scheduleReminder(updated);
          }
        } catch (_) {
          // Keep the updated reminder if scheduling is unavailable.
        }
      }

      if (!mounted) return;

      await _refreshDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).homeReminderSnoozed),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).homeReminderSnoozeFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlantPulseScaffold(
      currentIndex: 0,
      child: ColoredBox(
        color: _background,
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 700;

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  compact ? 7 : 11,
                  16,
                  compact ? 5 : 9,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHero(compact),
                    SizedBox(height: compact ? 9 : 12),
                    _buildScanButton(compact),
                    SizedBox(height: compact ? 9 : 12),
                    _buildGardenSection(compact),
                    SizedBox(height: compact ? 8 : 11),
                    _buildTasksHeader(compact),
                    const SizedBox(height: 5),
                    Expanded(child: _buildTasksContent(compact)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHero(bool compact) {
    return SizedBox(
      height: compact ? 260 : 300,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/garden_sunlight.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _green),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.30),
                    const Color(0xFF102D1B).withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 11 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.eco_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'PLANTPULSE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.white.withValues(alpha: 0.20),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _refreshDashboard,
                          child: const Padding(
                            padding: EdgeInsets.all(9),
                            child: Icon(
                              Icons.refresh_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    _greeting(AppLocalizations.of(context)),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _displayName(AppLocalizations.of(context)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 23 : 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    AppLocalizations.of(context).homeHeroSubtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 10,
                    ),
                  ),
                  SizedBox(height: compact ? 9 : 12),
                  _buildStatistics(compact),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics(bool compact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 15,
        vertical: compact ? 7 : 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.19),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _statItem(
            Icons.local_florist_rounded,
            '${_plants.length}',
            AppLocalizations.of(context).plants,
          ),
          Divider(
            height: 7,
            thickness: 0.6,
            color: Colors.white.withValues(alpha: 0.25),
          ),
          _statItem(
            Icons.health_and_safety_rounded,
            '${_diagnoses.length}',
            AppLocalizations.of(context).scans,
          ),
          Divider(
            height: 7,
            thickness: 0.6,
            color: Colors.white.withValues(alpha: 0.25),
          ),
          _statItem(
            Icons.notifications_active_rounded,
            '${_todayReminders.length}',
            AppLocalizations.of(context).homeTasksDue,
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return SizedBox(
      height: 23,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanButton(bool compact) {
    return Material(
      color: _brightGreen,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _openScan,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: compact ? 57 : 64,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [Color(0xFF42A94F), Color(0xFF65C96A)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _green.withValues(alpha: 0.17),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 38 : 43,
                height: compact ? 38 : 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).homeScanButtonTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      AppLocalizations.of(context).homeScanButtonSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGardenSection(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).homeExploreGarden,
                style: TextStyle(
                  color: _darkGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton(
              onPressed: _openPlants,
              style: TextButton.styleFrom(
                foregroundColor: _green,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '${AppLocalizations.of(context).myPlants}  ›',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 5 : 7),
        SizedBox(
          height: compact ? 83 : 96,
          child: Row(
            children: [
              Expanded(
                child: _gardenPhoto(
                  'assets/images/garden_bench.jpeg',
                  AppLocalizations.of(context).homeGardenLife,
                  compact,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _gardenPhoto(
                  'assets/images/lakeside_garden.jpeg',
                  AppLocalizations.of(context).homeFindCalm,
                  compact,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _gardenPhoto(
                  'assets/images/bamboo_path.jpeg',
                  AppLocalizations.of(context).homeGrowGreen,
                  compact,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _gardenPhoto(String asset, String label, bool compact) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openPlants,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    color: const Color(0xFFDCEBDD),
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: _green,
                    ),
                  ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.58),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 8,
              right: 5,
              bottom: compact ? 6 : 8,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 9 : 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksHeader(bool compact) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).homeCareTasksTitle,
                style: TextStyle(
                  color: _darkGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 2),
              Text(
                AppLocalizations.of(context).homeCareTasksSubtitle,
                style: TextStyle(color: _muted, fontSize: 9),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context).addReminder,
          onPressed: () => _openAlerts(composer: true),
          icon: const Icon(Icons.add_circle_rounded, color: _green, size: 23),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        ),
        TextButton(
          onPressed: () => _openAlerts(),
          style: TextButton.styleFrom(
            foregroundColor: _green,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            '${AppLocalizations.of(context).homeViewAll}  ›',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildTasksContent(bool compact) {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: PlantPulseColors.green,
          ),
        ),
      );
    }

    if (_error != null) {
      return _buildError();
    }

    final tasks = _todayReminders;

    if (tasks.isEmpty) {
      return _buildEmptyTasks(compact);
    }

    return _buildCareTask(tasks.first, compact);
  }

  Widget _buildEmptyTasks(bool compact) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 9 : 13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4E8),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFD9E9D6)),
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 42 : 48,
            height: compact ? 42 : 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.spa_rounded, color: _green, size: 25),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).homeGardenCaughtUp,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _darkGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).homeNoTasksToday,
                  maxLines: 2,
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
                const SizedBox(height: 5),
                InkWell(
                  onTap: () => _openAlerts(composer: true),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_circle_rounded, color: _green, size: 15),
                        SizedBox(width: 5),
                        Text(
                          AppLocalizations.of(context).homeAddReminderAction,
                          style: TextStyle(
                            color: _green,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.check_circle_rounded,
            color: _green.withValues(alpha: 0.75),
            size: 21,
          ),
        ],
      ),
    );
  }

  Widget _buildCareTask(PlantReminder reminder, bool compact) {
    final overdue = reminder.scheduledAt.isBefore(DateTime.now());
    final time = TimeOfDay.fromDateTime(reminder.scheduledAt).format(context);

    return Container(
      margin: EdgeInsets.only(bottom: compact ? 5 : 7),
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3ECE2)),
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 33 : 37,
            height: compact ? 33 : 37,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_reminderIcon(reminder.type), color: _green, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  reminder.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF2B4931),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reminder.plantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                overdue
                    ? AppLocalizations.of(context).homeOverdue
                    : AppLocalizations.of(context).today,
                style: TextStyle(
                  color:
                      overdue
                          ? const Color(0xFFC16D4B)
                          : const Color(0xFF52865A),
                  fontWeight: FontWeight.w900,
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 2),
              Text(time, style: const TextStyle(color: _muted, fontSize: 9)),
            ],
          ),
          const SizedBox(width: 3),
          IconButton(
            tooltip: AppLocalizations.of(context).homeSnoozeTooltip,
            onPressed: () => _snoozeReminder(reminder),
            icon: const Icon(
              Icons.snooze_rounded,
              color: Color(0xFF64866B),
              size: 18,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 29, minHeight: 32),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).homeMarkDoneTooltip,
            onPressed: () => _completeReminder(reminder),
            icon: const Icon(
              Icons.check_circle_rounded,
              color: _green,
              size: 20,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 29, minHeight: 32),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  IconData _reminderIcon(PlantReminderType type) {
    switch (type) {
      case PlantReminderType.watering:
        return Icons.water_drop_outlined;
      case PlantReminderType.treatment:
        return Icons.healing_outlined;
      case PlantReminderType.checkup:
        return Icons.health_and_safety_outlined;
      case PlantReminderType.followUp:
        return Icons.event_available_outlined;
    }
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE3ECE2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Color(0xFF9B7957),
            size: 27,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(color: Color(0xFF526456), fontSize: 10),
            ),
          ),
          TextButton(
            onPressed: _refreshDashboard,
            child: Text(AppLocalizations.of(context).homeRetry),
          ),
        ],
      ),
    );
  }
}
