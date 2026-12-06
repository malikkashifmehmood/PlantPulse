import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/models/plant_diagnosis.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../../core/storage/storage_keys.dart';

class DiagnosisRepository {
  DiagnosisRepository(this._storage);

  final LocalStorageService _storage;

  String _keyForScope(String scope) {
    final normalizedScope = scope.trim();

    if (normalizedScope.isEmpty) {
      throw ArgumentError.value(scope, 'scope', 'Must not be empty.');
    }

    return '${StorageKeys.cachedDiagnoses}_'
        '${Uri.encodeComponent(normalizedScope)}';
  }

  List<PlantDiagnosis> loadDiagnoses(String scope) {
    final json = _storage.readString(_keyForScope(scope));

    if (json == null || json.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(json);

      if (decoded is! List) {
        throw const FormatException('Stored diagnoses must be a list.');
      }

      return decoded.map<PlantDiagnosis>((item) {
        if (item is! Map) {
          throw const FormatException('Invalid diagnosis record.');
        }

        return PlantDiagnosis.fromJson(Map<String, dynamic>.from(item));
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      throw const FormatException(
        'Saved diagnosis data is invalid or cannot be decoded.',
      );
    }
  }

  List<PlantDiagnosis> loadForPlant(String scope, String plantId) {
    return loadDiagnoses(
      scope,
    ).where((diagnosis) => diagnosis.plantId == plantId).toList();
  }

  Future<void> saveDiagnosis(String scope, PlantDiagnosis diagnosis) async {
    final diagnoses = loadDiagnoses(scope);
    final index = diagnoses.indexWhere((item) => item.id == diagnosis.id);

    if (index == -1) {
      diagnoses.add(diagnosis);
    } else {
      diagnoses[index] = diagnosis;
    }

    diagnoses.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final encoded = jsonEncode(
      diagnoses.map((item) => item.toJson()).toList(),
    );

    await _storage.saveString(_keyForScope(scope), encoded);
  }

  Future<int> deleteSelectedForPlant(
    String scope,
    String plantId,
    Set<String> diagnosisIds,
  ) async {
    if (diagnosisIds.isEmpty) return 0;

    final diagnoses = loadDiagnoses(scope);

    final selected = diagnoses.where(
      (diagnosis) =>
          diagnosis.plantId == plantId &&
          diagnosisIds.contains(diagnosis.id),
    ).toList();

    if (selected.isEmpty) return 0;

    final remaining = diagnoses.where(
      (diagnosis) =>
          !(diagnosis.plantId == plantId &&
              diagnosisIds.contains(diagnosis.id)),
    ).toList();

    final encoded = jsonEncode(
      remaining.map((item) => item.toJson()).toList(),
    );

    await _storage.saveString(_keyForScope(scope), encoded);
    await _deleteDiagnosisImages(selected);

    return selected.length;
  }

  /// Deletes selected diagnoses across every plant in this user's history.
  Future<int> deleteSelectedForHistory(
    String scope,
    Set<String> diagnosisIds,
  ) async {
    if (diagnosisIds.isEmpty) return 0;

    final diagnoses = loadDiagnoses(scope);

    final selected = diagnoses
        .where((diagnosis) => diagnosisIds.contains(diagnosis.id))
        .toList();

    if (selected.isEmpty) return 0;

    final remaining = diagnoses
        .where((diagnosis) => !diagnosisIds.contains(diagnosis.id))
        .toList();

    final encoded = jsonEncode(
      remaining.map((item) => item.toJson()).toList(),
    );

    // Save the updated history before attempting image cleanup.
    await _storage.saveString(_keyForScope(scope), encoded);
    await _deleteDiagnosisImages(selected);

    return selected.length;
  }

  /// Deletes the complete diagnosis history for this user across all plants.
  Future<int> deleteAllForHistory(String scope) async {
    final diagnoses = loadDiagnoses(scope);

    if (diagnoses.isEmpty) return 0;

    // Persist the empty history before attempting image cleanup.
    await _storage.saveString(_keyForScope(scope), jsonEncode([]));
    await _deleteDiagnosisImages(diagnoses);

    return diagnoses.length;
  }

  Future<void> _deleteDiagnosisImages(
    List<PlantDiagnosis> diagnoses,
  ) async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final imageDirectory = Directory(
        '${documents.path}${Platform.pathSeparator}plant_images',
      );

      final safeDirectory = imageDirectory.absolute.path;
      final directoryPrefix =
          '$safeDirectory${Platform.pathSeparator}';

      for (final diagnosis in diagnoses) {
        final imagePath = diagnosis.imagePath;

        if (imagePath == null || imagePath.trim().isEmpty) continue;

        try {
          final imageFile = File(imagePath).absolute;
          final normalizedPath = imageFile.path;

          // Never delete an image outside the dedicated app image folder.
          if (!normalizedPath.startsWith(directoryPrefix)) continue;

          if (await imageFile.exists()) {
            await imageFile.delete();
          }
        } catch (_) {
          // Image cleanup must not undo a successfully deleted diagnosis.
        }
      }
    } catch (_) {
      // History deletion remains successful if image cleanup is unavailable.
    }
  }

  Future<void> deleteForPlant(String scope, String plantId) async {
    final diagnoses = loadDiagnoses(scope)
      ..removeWhere((diagnosis) => diagnosis.plantId == plantId);

    final encoded = jsonEncode(
      diagnoses.map((item) => item.toJson()).toList(),
    );

    await _storage.saveString(_keyForScope(scope), encoded);
  }
}
