import 'package:flutter_test/flutter_test.dart';
import 'package:plantpulse/core/models/plant_diagnosis.dart';

void main() {
  PlantDiagnosis createDiagnosis(String result) {
    return PlantDiagnosis(
      id: 'diagnosis-1',
      plantId: 'plant-1',
      plantName: 'Tomato',
      species: 'Tomato',
      result: result,
      confidence: 0.98,
      symptoms: const [],
      createdAt: DateTime(2026, 11, 29),
    );
  }

  group('PlantDiagnosis.isHealthy', () {
    test('recognizes the original healthy label', () {
      expect(createDiagnosis('healthy').isHealthy, isTrue);
    });

    test('recognizes the displayed healthy tomato leaf label', () {
      expect(createDiagnosis('Healthy Tomato Leaf').isHealthy, isTrue);
    });

    test('recognizes the model class name', () {
      expect(createDiagnosis('Tomato___healthy').isHealthy, isTrue);
    });

    test('ignores surrounding whitespace and letter case', () {
      expect(createDiagnosis('  HEALTHY TOMATO LEAF  ').isHealthy, isTrue);
    });

    test('does not classify a disease as healthy', () {
      expect(createDiagnosis('Early Blight').isHealthy, isFalse);
    });

    test('does not classify an empty result as healthy', () {
      expect(createDiagnosis('').isHealthy, isFalse);
    });
  });
}
