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
import '../scan/scan_screen.dart';

class LowConfidenceScreen extends StatefulWidget {
  const LowConfidenceScreen({
    super.key,
    required this.imageFile,
    this.prediction,
    this.plant,
    this.auth,
    this.validatorRejected = false,
  });

  final File imageFile;
  final PlantPulsePrediction? prediction;
  final Plant? plant;
  final FirebaseAuth? auth;
  final bool validatorRejected;

  @override
  State<LowConfidenceScreen> createState() => _LowConfidenceScreenState();
}

class _LowConfidenceScreenState extends State<LowConfidenceScreen> {
  bool _saving = false;
  bool _saved = false;
  bool _saveAttempted = false;

  FirebaseAuth? get _auth {
    if (widget.auth != null) return widget.auth;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance;
  }

  String get _scope => _auth?.currentUser?.uid ?? 'guest';

  double get _confidence =>
      (widget.prediction?.confidence ?? 0.0).clamp(0.0, 1.0).toDouble();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.plant != null &&
          !widget.validatorRejected) {
        _saveDiagnosis();
      }
    });
  }

  Future<void> _saveDiagnosis() async {
    final plant = widget.plant;

    if (widget.validatorRejected ||
        widget.prediction == null ||
        plant == null ||
        _saving ||
        _saved ||
        _saveAttempted) {
      return;
    }

    final l10n = AppLocalizations.of(context);

    setState(() {
      _saving = true;
      _saveAttempted = true;
    });

    try {
      final diagnosisRepository = AppServicesScope.of(context).diagnoses;
      final scope = _scope;

      final diagnosisId = DateTime.now().microsecondsSinceEpoch.toString();
      String? savedImagePath;

      // Preserve the original scan image in the app's private documents folder.
      try {
        if (widget.imageFile.existsSync()) {
          final documentsDirectory = await getApplicationDocumentsDirectory();
          final imageDirectory = Directory(
            '${documentsDirectory.path}/plant_images',
          );

          if (!await imageDirectory.exists()) {
            await imageDirectory.create(recursive: true);
          }

          final originalExtension =
              widget.imageFile.path.contains('.')
                  ? '.${widget.imageFile.path.split('.').last.toLowerCase()}'
                  : '.jpg';

          final extension =
              ['.jpg', '.jpeg', '.png', '.webp'].contains(originalExtension)
                  ? originalExtension
                  : '.jpg';

          final safePlantId = plant.id.replaceAll(
            RegExp(r'[^a-zA-Z0-9_-]'),
            '_',
          );

          final destination = File(
            '${imageDirectory.path}/${safePlantId}_$diagnosisId$extension',
          );

          await widget.imageFile.copy(destination.path);
          savedImagePath = destination.path;
        }
      } catch (_) {
        // Keep saving the diagnosis even if image copying fails.
      }

      final diagnosis = PlantDiagnosis(
        id: diagnosisId,
        plantId: plant.id,
        plantName: plant.name,
        species: plant.species,
        result: widget.prediction!.displayName,
        confidence: _confidence,
        symptoms: const [],
        createdAt: DateTime.now(),
        imagePath: savedImagePath,
      );

      await diagnosisRepository.saveDiagnosis(scope, diagnosis);

      if (!mounted) return;

      setState(() {
        _saved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.lowConfidenceSavedForPlant(plant.name))),
      );
    } catch (error, stackTrace) {
      debugPrint('Low-confidence diagnosis save failed: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _saveAttempted = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.lowConfidenceSaveFailed)));
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _buildSaveStatus(AppLocalizations l10n) {
    if (widget.validatorRejected ||
        widget.prediction == null ||
        widget.plant == null) {
      return const SizedBox.shrink();
    }

    final String message;

    if (_saved) {
      message = l10n.lowConfidenceSavedHistory;
    } else if (_saving) {
      message = l10n.lowConfidenceSaving;
    } else {
      message = l10n.lowConfidenceCanSaveHistory;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: PlantPulseColors.muted, fontSize: 12),
          ),
          if (!_saved && !_saving) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _saveDiagnosis,
              icon: const Icon(Icons.bookmark_border_rounded),
              label: Text(l10n.savePrediction),
            ),
          ],
        ],
      ),
    );
  }

  void _retakePhoto() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => ScanScreen(plant: widget.plant)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.closeResult,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(l10n.scanResult),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.file(
                      widget.imageFile,
                      height: 190,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => Container(
                            height: 190,
                            color: PlantPulseColors.mint,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              size: 64,
                              color: PlantPulseColors.muted,
                            ),
                          ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _retakePhoto,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retake the photo'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const ExpertScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.support_agent_rounded),
                    label: const Text('Ask PlantDoctor'),
                  ),
                  const SizedBox(height: 22),
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: PlantPulseColors.warning,
                    size: 42,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.lowConfidenceTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.validatorRejected
                                ? 'Image check'
                                : 'Disease predicted',
                            style: const TextStyle(
                              color: PlantPulseColors.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.validatorRejected
                                ? 'This image was not accepted as a tomato leaf. Disease analysis was not performed.'
                                : 'Not sure',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Divider(height: 28),
                          const Text(
                            'Plant name',
                            style: TextStyle(
                              color: PlantPulseColors.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.plant?.name ?? 'Not selected',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Plant species',
                            style: TextStyle(
                              color: PlantPulseColors.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.plant?.species ?? 'Not selected',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.plant != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.plantLabel(widget.plant!.name),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    _buildSaveStatus(l10n),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.photoTipsTitle,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          _Tip(
                            icon: Icons.wb_sunny_outlined,
                            text: l10n.useBetterLighting,
                          ),
                          _Tip(
                            icon: Icons.crop_free_rounded,
                            text: l10n.keepLeafInFrame,
                          ),
                          _Tip(
                            icon: Icons.pan_tool_alt_outlined,
                            text: l10n.holdPhoneSteady,
                          ),
                          _Tip(
                            icon: Icons.center_focus_strong_rounded,
                            text: l10n.focusAffectedArea,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: PlantPulseColors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
