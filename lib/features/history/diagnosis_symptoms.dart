import '../../l10n/app_localizations.dart';

/// Converts a stored diagnosis name or AI class identifier into the
/// currently selected language without changing the saved value.
String localizedDiseaseName(String result, AppLocalizations l10n) {
  return switch (result.trim().toLowerCase()) {
    'bacterial spot' || 'tomato___bacterial_spot' =>
      l10n.treatmentBacterialSpotTitle,
    'early blight' || 'tomato___early_blight' =>
      l10n.treatmentEarlyBlightTitle,
    'late blight' || 'tomato___late_blight' =>
      l10n.treatmentLateBlightTitle,
    'leaf mold' || 'tomato___leaf_mold' =>
      l10n.treatmentLeafMoldTitle,
    'septoria leaf spot' || 'tomato___septoria_leaf_spot' =>
      l10n.treatmentSeptoriaTitle,
    'spider mites' || 'tomato___spider_mites two-spotted_spider_mite' =>
      l10n.treatmentSpiderMitesTitle,
    'target spot' || 'tomato___target_spot' =>
      l10n.treatmentTargetSpotTitle,
    'yellow leaf curl virus' ||
    'tomato yellow leaf curl virus' ||
    'tomato___tomato_yellow_leaf_curl_virus' =>
      l10n.treatmentYellowLeafCurlTitle,
    'tomato mosaic virus' || 'tomato___tomato_mosaic_virus' =>
      l10n.treatmentMosaicVirusTitle,
    'healthy tomato leaf' || 'healthy' || 'tomato___healthy' =>
      l10n.treatmentHealthyTitle,
    _ => result,
  };
}

/// Returns typical signs associated with a saved AI diagnosis.
/// These are reference signs, not symptoms manually recorded by the user.
List<String> typicalDiagnosisSymptoms(
  String result,
  AppLocalizations l10n,
) {
  final String? encoded = switch (result.trim().toLowerCase()) {
    'bacterial spot' || 'tomato___bacterial_spot' =>
      l10n.diagnosisSymptomsBacterialSpot,
    'early blight' || 'tomato___early_blight' =>
      l10n.diagnosisSymptomsEarlyBlight,
    'late blight' || 'tomato___late_blight' =>
      l10n.diagnosisSymptomsLateBlight,
    'leaf mold' || 'tomato___leaf_mold' =>
      l10n.diagnosisSymptomsLeafMold,
    'septoria leaf spot' || 'tomato___septoria_leaf_spot' =>
      l10n.diagnosisSymptomsSeptoria,
    'spider mites' || 'tomato___spider_mites two-spotted_spider_mite' =>
      l10n.diagnosisSymptomsSpiderMites,
    'target spot' || 'tomato___target_spot' =>
      l10n.diagnosisSymptomsTargetSpot,
    'yellow leaf curl virus' || 'tomato yellow leaf curl virus' ||
    'tomato___tomato_yellow_leaf_curl_virus' =>
      l10n.diagnosisSymptomsYellowLeafCurl,
    'tomato mosaic virus' || 'tomato___tomato_mosaic_virus' =>
      l10n.diagnosisSymptomsMosaicVirus,
    'healthy tomato leaf' || 'healthy' || 'tomato___healthy' =>
      l10n.diagnosisSymptomsHealthy,
    _ => null,
  };

  if (encoded == null || encoded.isEmpty) return const [];

  return encoded
      .split('|')
      .map((symptom) => symptom.trim())
      .where((symptom) => symptom.isNotEmpty)
      .toList(growable: false);
}
