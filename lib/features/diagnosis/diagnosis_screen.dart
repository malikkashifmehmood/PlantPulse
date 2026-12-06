import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../core/models/plant.dart';
import '../../core/models/plant_diagnosis.dart';
import '../../core/network/plantpulse_api.dart';
import '../../l10n/app_localizations.dart';
import '../expert/expert_screen.dart';
import '../alerts/plant_reminders_section.dart';
import '../../core/models/plant_reminder.dart';
import '../treatment/treatment_screen.dart';
import '../history/diagnosis_symptoms.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({
    super.key,
    required this.prediction,
    required this.imageFile,
    this.plant,
  });

  final Plant? plant;
  final PlantPulsePrediction prediction;
  final File imageFile;

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  bool _saving = false;
  bool _saved = false;
  bool _saveAttempted = false;

  String get _scope {
    if (Firebase.apps.isEmpty) return 'guest';
    return FirebaseAuth.instance.currentUser?.uid ?? 'guest';
  }

  double get _confidence =>
      widget.prediction.confidence.clamp(0.0, 1.0).toDouble();

  bool get _isHealthy => widget.prediction.predictedClass == 'Tomato___healthy';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.plant != null) {
        _saveDiagnosis();
      }
    });
  }

  Future<void> _saveDiagnosis() async {
    final plant = widget.plant;

    if (plant == null || _saving || _saved || _saveAttempted) {
      return;
    }

    setState(() {
      _saving = true;
      _saveAttempted = true;
    });

    try {
      final diagnosisId = DateTime.now().microsecondsSinceEpoch.toString();
      String? savedImagePath;

      try {
        final documents = await getApplicationDocumentsDirectory();
        final imageDirectory = Directory(
          '${documents.path}${Platform.pathSeparator}plant_images',
        );
        await imageDirectory.create(recursive: true);

        final sourcePath = widget.imageFile.path;
        final dot = sourcePath.lastIndexOf('.');
        final candidateExtension =
            dot >= 0 ? sourcePath.substring(dot).toLowerCase() : '.jpg';

        final extension =
            ['.jpg', '.jpeg', '.png', '.webp'].contains(candidateExtension)
                ? candidateExtension
                : '.jpg';

        final safePlantId = plant.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

        final destination = File(
          '${imageDirectory.path}${Platform.pathSeparator}${safePlantId}_$diagnosisId$extension',
        );

        savedImagePath = (await widget.imageFile.copy(destination.path)).path;
      } catch (_) {
        savedImagePath = null;
      }

      final diagnosis = PlantDiagnosis(
        id: diagnosisId,
        plantId: plant.id,
        plantName: plant.name,
        species: plant.species,
        result: widget.prediction.displayName,
        confidence: _confidence,
        symptoms: const [],
        createdAt: DateTime.now(),
        imagePath: savedImagePath,
      );

      if (!mounted) return;

      await AppServicesScope.of(
        context,
      ).diagnoses.saveDiagnosis(_scope, diagnosis);

      if (!mounted) return;

      setState(() {
        _saved = true;
      });

      final l10n = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.diagnosisSavedForPlant(plant.name))),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _saveAttempted = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).diagnosisSaveFailed),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  void _openTreatmentPlan() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder:
            (_) => TreatmentScreen(
              prediction: widget.prediction,
              plantName: widget.plant?.name,
              species: widget.plant?.species,
              plantId: widget.plant?.id,
              userScope: _scope,
            ),
      ),
    );
  }

  void _openExpert() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ExpertScreen()),
    );
  }

  Widget _buildImage(double height) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.file(
        widget.imageFile,
        width: double.infinity,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: double.infinity,
            height: height,
            color: PlantPulseColors.mint,
            alignment: Alignment.center,
            child: const Icon(
              Icons.eco_rounded,
              size: 76,
              color: PlantPulseColors.green,
            ),
          );
        },
      ),
    );
  }

  Widget _diagnosisDetail(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: PlantPulseColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildDiseaseSymptoms(AppLocalizations l10n) {
    final isUrdu = l10n.localeName == 'ur';
    final symptoms = typicalDiagnosisSymptoms(
      widget.prediction.predictedClass,
      l10n,
    );

    if (symptoms.isEmpty) {
      return Align(
        alignment: isUrdu ? Alignment.centerRight : Alignment.centerLeft,
        child: Text(
          l10n.diagnosisNoneAvailable,
          style: TextStyle(color: PlantPulseColors.muted, fontSize: 13),
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        for (final symptom in symptoms)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: 6,
                      right: isUrdu ? 0 : 7,
                      left: isUrdu ? 7 : 0,
                    ),
                    child: Icon(
                      Icons.circle,
                      size: 6,
                      color: PlantPulseColors.green,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      symptom,
                      textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: PlantPulseColors.mint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            l10n.diagnosisPlantDoctorGuidance,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 12,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveStatus(AppLocalizations l10n) {
    if (widget.plant == null) {
      return const SizedBox.shrink();
    }

    final String message;
    final Color color;

    if (_saved) {
      message = l10n.diagnosisSavedHistory;
      color = PlantPulseColors.green;
    } else if (_saving) {
      message = l10n.diagnosisSavingHistory;
      color = PlantPulseColors.muted;
    } else {
      message = l10n.diagnosisWillSaveHistory;
      color = PlantPulseColors.muted;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Text(
        message,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _openTreatmentReminder(AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder:
          (_) => PlantRemindersSection(
            scope: _scope,
            composerOnly: true,
            openAddOnLoad: true,
            initialPlantId: widget.plant?.id,
            initialReminderType: PlantReminderType.treatment,
            initialReminderTitle: l10n.diagnosisReminderTitle(
              localizedDiseaseName(widget.prediction.displayName, l10n),
            ),
            initialReminderNotes: l10n.diagnosisReminderNotes(
              localizedDiseaseName(widget.prediction.displayName, l10n),
            ),
          ),
    );
  }

  Widget _buildActionButtons(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: _openTreatmentPlan,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Text(l10n.diagnosisViewTreatment),
          ),
        ),
        const SizedBox(height: 10),
        if (!_isHealthy) ...[
          OutlinedButton.icon(
            onPressed: () => _openTreatmentReminder(l10n),
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l10n.addReminder),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            if (widget.plant != null) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving || _saved ? null : _saveDiagnosis,
                  icon: Icon(
                    _saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                  label: Text(
                    _saving
                        ? l10n.diagnosisSaving
                        : _saved
                        ? l10n.diagnosisSaved
                        : l10n.diagnosisSave,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openExpert,
                icon: const Icon(Icons.support_agent_rounded),
                label: Text(l10n.diagnosisExpert),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plant = widget.plant;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.diagnosisTitle),
        actions: [
          if (plant != null)
            IconButton(
              onPressed: _saving || _saved ? null : _saveDiagnosis,
              icon: Icon(
                _saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              ),
              tooltip:
                  _saved ? l10n.diagnosisSaved : l10n.diagnosisSavePrediction,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final imageHeight =
                      (constraints.maxWidth * 0.42)
                          .clamp(125.0, 180.0)
                          .toDouble();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImage(imageHeight),
                      const SizedBox(height: 14),
                      if (_isHealthy) ...[
                        Text(
                          l10n.diagnosisHealthyLeaf,
                          style: TextStyle(
                            color: PlantPulseColors.green,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      _diagnosisDetail(
                        l10n.diagnosisPlantDisease,
                        _isHealthy
                            ? l10n.diagnosisNone
                            : localizedDiseaseName(
                              widget.prediction.displayName,
                              l10n,
                            ),
                      ),
                      const SizedBox(height: 9),
                      _diagnosisDetail(
                        l10n.plantsNameLabel,
                        plant?.name ?? l10n.diagnosisNotSpecified,
                      ),
                      const SizedBox(height: 9),
                      _diagnosisDetail(
                        l10n.plantsSpeciesLabel,
                        plant?.species ?? l10n.diagnosisTomato,
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment:
                            l10n.localeName == 'ur'
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                        child: Text(
                          l10n.diagnosisSymptomsLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_isHealthy)
                        Align(
                          alignment:
                              l10n.localeName == 'ur'
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                          child: Text(
                            l10n.diagnosisNone,
                            style: TextStyle(
                              color: PlantPulseColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        )
                      else
                        _buildDiseaseSymptoms(l10n),
                      _buildSaveStatus(l10n),
                      const SizedBox(height: 18),
                      _buildActionButtons(l10n),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
