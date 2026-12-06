import 'dart:io';

import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../core/models/plant_diagnosis.dart';
import '../history/diagnosis_symptoms.dart';
import '../../l10n/app_localizations.dart';

class SavedDiagnosisDetailScreen extends StatelessWidget {
  const SavedDiagnosisDetailScreen({super.key, required this.diagnosis});

  final PlantDiagnosis diagnosis;

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final healthy = diagnosis.isHealthy;
    final typicalSymptoms =
        diagnosis.symptoms.isEmpty
            ? typicalDiagnosisSymptoms(diagnosis.result, l10n)
            : const <String>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedDiagnosisDetailsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF274B2F), Color(0xFF75A861)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Icon(
                  healthy
                      ? Icons.check_circle_rounded
                      : Icons.health_and_safety_rounded,
                  color: Colors.white,
                  size: 54,
                ),
                const SizedBox(height: 14),
                Text(
                  localizedDiseaseName(diagnosis.result, l10n),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (diagnosis.imagePath != null && diagnosis.imagePath!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(diagnosis.imagePath!),
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imageUnavailable(l10n),
              ),
            )
          else
            _imageUnavailable(l10n),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.local_florist_outlined,
                    color: PlantPulseColors.green,
                  ),
                  title: Text(l10n.savedDiagnosisPlant),
                  subtitle: Text(diagnosis.plantName),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.category_outlined,
                    color: PlantPulseColors.green,
                  ),
                  title: Text(l10n.savedDiagnosisSpecies),
                  subtitle: Text(diagnosis.species),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.calendar_today_outlined,
                    color: PlantPulseColors.green,
                  ),
                  title: Text(l10n.savedDiagnosisScanDate),
                  subtitle: Text(_formatDate(diagnosis.createdAt)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            diagnosis.symptoms.isEmpty && typicalSymptoms.isNotEmpty
                ? l10n.diagnosisTypicalSymptomsTitle
                : l10n.savedDiagnosisSymptoms,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child:
                  diagnosis.symptoms.isNotEmpty
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children:
                            diagnosis.symptoms.map((symptom) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: PlantPulseColors.green,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(symptom)),
                                  ],
                                ),
                              );
                            }).toList(),
                      )
                      : typicalSymptoms.isNotEmpty
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.diagnosisTypicalSymptomsNote,
                            style: const TextStyle(
                              color: PlantPulseColors.muted,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...typicalSymptoms.map(
                            (symptom) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: PlantPulseColors.green,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(symptom)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                      : Text(
                        l10n.savedDiagnosisNoSymptoms,
                        style: const TextStyle(
                          color: PlantPulseColors.muted,
                          height: 1.5,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageUnavailable(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      height: 110,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: PlantPulseColors.muted.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        l10n.historyImageNotStored,
        textAlign: TextAlign.center,
        style: const TextStyle(color: PlantPulseColors.muted),
      ),
    );
  }
}
