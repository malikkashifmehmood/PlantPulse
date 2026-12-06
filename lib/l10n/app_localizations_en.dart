// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PlantPulse';

  @override
  String get settings => 'Settings';

  @override
  String get security => 'SECURITY';

  @override
  String get privacy => 'PRIVACY';

  @override
  String get aiOffline => 'AI & OFFLINE';

  @override
  String get app => 'APP';

  @override
  String get dangerZone => 'DANGER ZONE';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu';

  @override
  String get biometricLock => 'Biometric lock';

  @override
  String get protectDevice => 'Protect the app on this device';

  @override
  String get activeSessions => 'Active sessions';

  @override
  String get signInSecurity => 'Sign-in security';

  @override
  String get cameraPermissions => 'Camera permissions';

  @override
  String get cameraPermissionDescription => 'Only requested when scanning';

  @override
  String get optionalAnalytics => 'Optional analytics';

  @override
  String get analyticsDescription => 'Off by default';

  @override
  String get exportInspectionLogs => 'Export inspection logs';

  @override
  String get offlineModel => 'Offline model';

  @override
  String get offlineModelDescription => 'Use supported on-device diagnosis';

  @override
  String get modelInformation => 'Model information';

  @override
  String get notifications => 'Notifications';

  @override
  String get units => 'Units';

  @override
  String get metric => 'Metric';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountDescription =>
      'Requires confirmation before any destructive action';

  @override
  String get deleteAccountConfirmation => 'Delete account?';

  @override
  String get deleteAccountPlaceholder =>
      'Account deletion requires authenticated, server-side authorization and explicit confirmation.';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueAction => 'Continue';

  @override
  String goodMorning(Object name) {
    return 'Good morning, $name';
  }

  @override
  String goodAfternoon(Object name) {
    return 'Good afternoon, $name';
  }

  @override
  String goodEvening(Object name) {
    return 'Good evening, $name';
  }

  @override
  String get gardener => 'Gardener';

  @override
  String get gardenGreeting => 'Let\'s keep your garden thriving.';

  @override
  String get gardenHealth => 'Garden health';

  @override
  String get overview => 'Overview';

  @override
  String get gardenOverview => 'Garden overview';

  @override
  String get plants => 'Plants';

  @override
  String get myPlants => 'My plants';

  @override
  String get inYourGarden => 'In your garden';

  @override
  String get scans => 'Scans';

  @override
  String get totalInspections => 'Total inspections';

  @override
  String get totalScans => 'Total scans';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get scanNow => 'Scan now';

  @override
  String get scan => 'Scan';

  @override
  String get checkYourPlants => 'Check your plants';

  @override
  String get scanLeafDescription =>
      'Scan a leaf to check for possible disease.';

  @override
  String get scanLeaf => 'Scan a leaf';

  @override
  String get yourPlants => 'Your plants';

  @override
  String get recentPlants => 'Recent plants';

  @override
  String get lastScanToday => 'Last scan: today';

  @override
  String get lastScanTwoDaysAgo => 'Last scan: 2 days ago';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get healthy => 'Healthy';

  @override
  String get recentScans => 'Recent scans';

  @override
  String get earlyBlight => 'Early Blight';

  @override
  String get sampleGardenOverview => 'Sample garden overview';

  @override
  String get sampleScansNotice =>
      'Recent scans shown here are sample entries. Start a new scan to analyze a leaf image.';

  @override
  String get noPlantsYet => 'No plants added yet. Add a plant to get started.';

  @override
  String get noScansYet =>
      'No scans yet. Scan a leaf to see its diagnosis here.';

  @override
  String get dashboardLoadError =>
      'Unable to load your dashboard. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInToContinue => 'Sign in to continue caring for your plants.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get useBiometrics => 'Use biometrics';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get newHere => 'New here?';

  @override
  String get createAccount => 'Create account';

  @override
  String get authenticationSecurityNote =>
      'Authentication is handled securely by Firebase.';

  @override
  String get orLabel => 'OR';

  @override
  String unavailableTitle(Object feature) {
    return '$feature unavailable';
  }

  @override
  String unavailableSignInMessage(Object feature) {
    return '$feature sign-in is not configured yet. Please use email and password instead.';
  }

  @override
  String get ok => 'OK';

  @override
  String get invalidEmailOrPassword => 'Invalid email or password.';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailTooLong => 'Email is too long.';

  @override
  String get enterValidEmail => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordTooShort => 'Password must contain at least 8 characters.';

  @override
  String get passwordTooLong => 'Password is too long.';

  @override
  String get accountDisabled =>
      'This account has been disabled. Contact support.';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Please wait before trying again.';

  @override
  String get networkError => 'Network error. Check your internet connection.';

  @override
  String get signInNotEnabled => 'Email and password sign-in is not enabled.';

  @override
  String get unableToSignIn => 'Unable to sign in. Please try again.';

  @override
  String get passwordResetSent =>
      'If an account exists for this email, a password reset email has been sent.';

  @override
  String get unableToProcessRequest =>
      'Unable to process the request. Please try again.';

  @override
  String get unableToSwitchGuest =>
      'Unable to switch to Guest mode. Please try again.';

  @override
  String get createAccountDescription =>
      'Create an account to keep your plant care information organized.';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get fullNameRequired => 'Full name is required.';

  @override
  String get nameTooShort => 'Name must contain at least 2 characters.';

  @override
  String get nameTooLong => 'Name is too long.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Enter your password again';

  @override
  String get confirmPasswordRequired => 'Please confirm your password.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get createPasswordHint => 'Create a password';

  @override
  String get passwordRequirements => 'Password requirements:';

  @override
  String get passwordMinimumRequirement => 'At least 8 characters';

  @override
  String get passwordUppercaseRequirement =>
      'At least one uppercase letter (A-Z)';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get emailAlreadyInUse =>
      'An account already exists for this email address.';

  @override
  String get weakPassword => 'Choose a stronger password.';

  @override
  String get registrationNotEnabled =>
      'Email and password registration is not enabled.';

  @override
  String get unableToCreateAccount =>
      'Unable to create your account. Please try again.';

  @override
  String get onboardingEyebrowOne => 'AI-ASSISTED CROP HEALTH';

  @override
  String get onboardingTitleOne => 'Understand what affects your crops';

  @override
  String get onboardingBodyOne =>
      'Capture a clear leaf photo and PlantPulse uses AI to identify possible diseases. Predictions are estimates, not guaranteed diagnoses.';

  @override
  String get onboardingEyebrowTwo => 'THREE SIMPLE STEPS';

  @override
  String get onboardingTitleTwo => 'Snap. Analyze. Treat.';

  @override
  String get onboardingBodyTwo =>
      'Follow a simple workflow from leaf photography to AI-assisted results and practical plant-care guidance.';

  @override
  String get onboardingEyebrowThree => 'CONNECTED AI ANALYSIS';

  @override
  String get onboardingTitleThree => 'Analyze leaves with AI';

  @override
  String get onboardingBodyThree =>
      'PlantPulse sends your selected leaf image to its prediction server for analysis. A working network connection is required.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String get scanImageTips =>
      'Use good lighting, avoid glare, and keep the leaf in focus.';

  @override
  String get goodLighting => 'Good lighting';

  @override
  String get keepLeafClear => 'Keep leaf clear';

  @override
  String get avoidGlare => 'Avoid glare';

  @override
  String get tomatoOnlyScanNotice =>
      'This AI model is trained only on tomato leaves. Please scan a clear tomato leaf for the most reliable result.';

  @override
  String get invalidScanImage => 'Choose a valid image smaller than 8 MB.';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get choosePlant => 'Choose a plant';

  @override
  String get selectLeafImage => 'SELECT A LEAF IMAGE';

  @override
  String plantLabel(String plantName) {
    return 'Plant: $plantName';
  }

  @override
  String get addPlantBeforeScan =>
      'Add a plant in My Plants before starting a scan.';

  @override
  String get imageSelectionFailed =>
      'Unable to select the image. Please try again.';

  @override
  String scanPlant(String plantName) {
    return 'Scan $plantName';
  }

  @override
  String get closeAnalysis => 'Close analysis';

  @override
  String get analysisTitle => 'Analysis';

  @override
  String get analysisCouldNotFinish => 'Analysis could not finish';

  @override
  String get analyzingYourLeaf => 'Analyzing your leaf';

  @override
  String get analysisComplete => 'Analysis complete';

  @override
  String get analysisImageFailedDescription =>
      'We could not analyze this image. Check your connection and try again.';

  @override
  String get analysisProcessingDescription =>
      'Your leaf image is being processed by the trained CNN model.';

  @override
  String get analysisSuccessDescription =>
      'Your image has been successfully analyzed.';

  @override
  String get keepAppOpen => 'Keep the app open while your image is analyzed.';

  @override
  String get backToScan => 'Back to scan';

  @override
  String lowConfidenceSavedForPlant(String plantName) {
    return 'Low-confidence prediction saved for $plantName.';
  }

  @override
  String get lowConfidenceSaveFailed =>
      'Could not save prediction. Please try Save again.';

  @override
  String get lowConfidenceSavedHistory =>
      'Low-confidence result saved to this plant\'s history';

  @override
  String get lowConfidenceSaving => 'Saving prediction...';

  @override
  String get lowConfidenceCanSaveHistory =>
      'This uncertain result can be saved to this plant\'s history';

  @override
  String get savePrediction => 'Save prediction';

  @override
  String get closeResult => 'Close result';

  @override
  String get scanResult => 'Scan result';

  @override
  String get lowConfidenceTitle => 'I can\'t tell reliably from this photo';

  @override
  String get lowConfidenceDescription =>
      'The model is uncertain about this prediction. Please do not rely on it as a confirmed diagnosis.';

  @override
  String get modelPrediction => 'Model prediction';

  @override
  String get modelScore => 'Model score';

  @override
  String modelNameLabel(String modelName) {
    return 'Model: $modelName';
  }

  @override
  String get photoTipsTitle => 'Tips for a better photo';

  @override
  String get useBetterLighting => 'Use better lighting';

  @override
  String get keepLeafInFrame => 'Keep the leaf inside the frame';

  @override
  String get holdPhoneSteady => 'Hold the phone steady';

  @override
  String get focusAffectedArea => 'Focus clearly on the affected area';

  @override
  String get retakePhoto => 'Retake photo';

  @override
  String get askExpert => 'Ask AI Assistant';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get alertsSubtitle => 'Updates from your saved plant inspections';

  @override
  String get alertsLoadFailed =>
      'Saved inspection updates could not be loaded.';

  @override
  String get alertsNoUpdates =>
      'No inspection updates yet. Scan a plant and save its diagnosis to see relevant updates here.';

  @override
  String alertsNeedsAttention(int count) {
    return 'Needs attention ($count)';
  }

  @override
  String get alertsNoUnhealthy =>
      'Your saved inspections currently contain no results marked as unhealthy.';

  @override
  String alertsRecentInspections(int count) {
    return 'Recent inspections ($count)';
  }

  @override
  String get alertsViewHistory => 'View complete scan history';

  @override
  String alertsUnhealthyCount(int count) {
    return '$count inspection result(s) marked unhealthy';
  }

  @override
  String get alertsNoUnhealthyResults =>
      'No unhealthy results in saved inspections';

  @override
  String alertsSavedCount(int count) {
    return '$count saved inspection(s) available';
  }

  @override
  String get alertsModelScore => 'Model score';

  @override
  String get alertsAm => 'AM';

  @override
  String get alertsPm => 'PM';

  @override
  String diagnosisSavedForPlant(String plantName) {
    return 'Prediction saved for $plantName.';
  }

  @override
  String get diagnosisSaveFailed =>
      'Could not save prediction. Please try Save again.';

  @override
  String get diagnosisSavedHistory =>
      'Prediction saved to this plant\'s history';

  @override
  String get diagnosisSavingHistory => 'Saving prediction...';

  @override
  String get diagnosisWillSaveHistory =>
      'Prediction will be saved to this plant\'s history';

  @override
  String get diagnosisModelScore => 'Model score';

  @override
  String diagnosisModelName(String modelName) {
    return 'Model: $modelName';
  }

  @override
  String get diagnosisNotice =>
      'The model score is not a calibrated probability of being correct. This model has not been validated here on field images from Pakistan.';

  @override
  String get diagnosisViewTreatment => 'View Treatment Plan';

  @override
  String get diagnosisExpert => 'PlantDoctor';

  @override
  String get diagnosisTitle => 'Diagnosis';

  @override
  String get diagnosisSave => 'Save';

  @override
  String get diagnosisSaving => 'Saving...';

  @override
  String get diagnosisSaved => 'Saved';

  @override
  String get diagnosisSavePrediction => 'Save prediction';

  @override
  String get diagnosisAiPrediction => 'AI model prediction';

  @override
  String get diagnosisDetails => 'Prediction details';

  @override
  String get diagnosisHealthyDescription =>
      'The model classified this image as a healthy tomato leaf.';

  @override
  String diagnosisDiseaseDescription(String diseaseName) {
    return 'The model classified this image as $diseaseName. Use this result as an initial indication, not a confirmed diagnosis.';
  }

  @override
  String get savedDiagnosisDetailsTitle => 'Diagnosis Details';

  @override
  String savedDiagnosisModelScore(int confidence) {
    return '$confidence% model score';
  }

  @override
  String get savedDiagnosisPlant => 'Plant';

  @override
  String get savedDiagnosisSpecies => 'Species';

  @override
  String get savedDiagnosisScanDate => 'Scan date';

  @override
  String get savedDiagnosisSymptoms => 'Recorded symptoms';

  @override
  String get savedDiagnosisNoSymptoms =>
      'No symptoms were recorded for this scan.';

  @override
  String get savedDiagnosisDisclaimer =>
      'This is a saved AI model prediction, not a confirmed diagnosis. The model score is not a calibrated probability of being correct. Check the plant carefully and seek expert advice if symptoms persist.';

  @override
  String get expertInputInvalid =>
      'Please enter a question using words. Numbers or symbols alone are not enough.';

  @override
  String get expertInputUnrelated =>
      'I can help with tomato plant health and care. Please ask a question about your plant, its symptoms, watering, pests, or diseases.';

  @override
  String get expertTitle => 'PlantDoctor';

  @override
  String get expertSubtitle => 'Your AI-powered plant health companion.';

  @override
  String get expertClearConversation => 'Clear conversation';

  @override
  String get expertClearTitle => 'Clear conversation?';

  @override
  String get expertClearConfirmation =>
      'This will permanently delete the saved conversation for the current account on this device.';

  @override
  String get expertCancel => 'Cancel';

  @override
  String get expertClear => 'Clear';

  @override
  String get expertClearFailed => 'Could not clear the saved conversation.';

  @override
  String get expertLoadFailed =>
      'Saved conversation could not be loaded. Check your device storage and try again.';

  @override
  String get expertMessageTooLong => 'Messages cannot exceed 2,000 characters.';

  @override
  String get expertMessageSaveFailed =>
      'Your message could not be fully saved. Retry to recover your conversation.';

  @override
  String get expertRecoveryFailed =>
      'The conversation could not be recovered. Please try again.';

  @override
  String get expertOfflineDisclaimer =>
      'You are chatting with an automated offline assistant, not a human expert. Its guidance is general and does not replace a confirmed diagnosis.';

  @override
  String get expertEmptyTitle => 'How can I help your tomato plant?';

  @override
  String get expertEmptyDescription =>
      'Ask about leaf spots, yellowing, pests, watering, or any disease supported by PlantPulse.';

  @override
  String get expertPreparingReply => 'Plant Assistant is preparing a reply...';

  @override
  String get expertMessageHint => 'Describe your plant issue...';

  @override
  String get expertSendMessage => 'Send message';

  @override
  String get expertRetry => 'Retry';

  @override
  String get expertAm => 'AM';

  @override
  String get expertPm => 'PM';

  @override
  String historySavedCount(Object count) {
    return '$count saved diagnoses';
  }

  @override
  String get historyDiagnosisDetails => 'Diagnosis details';

  @override
  String get historyNoSymptoms => 'No symptoms were recorded for this scan.';

  @override
  String get historyTimePm => 'PM';

  @override
  String get historyDate => 'Date';

  @override
  String get historyClose => 'Close';

  @override
  String get historyRecordedSymptoms => 'Recorded symptoms';

  @override
  String get historyNoScans => 'No scans yet';

  @override
  String get historySearchHint => 'Search plants or diagnoses';

  @override
  String get historyDateSeparator => ' - ';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyUnableToLoad => 'Unable to load history';

  @override
  String get historyNoMatches => 'No matching scans';

  @override
  String get historySpecies => 'Species';

  @override
  String get historyResult => 'Result';

  @override
  String get historyDisease => 'Disease';

  @override
  String get historyNoMatchesDescription =>
      'Try another search term or change the selected filter.';

  @override
  String get historyPlantJourney => 'Your plant journey';

  @override
  String get historyLoadFailed =>
      'Your scan history could not be loaded. Please try again.';

  @override
  String get historyTryAgain => 'Try again';

  @override
  String get historyToday => 'Today';

  @override
  String get historyFilterIssues => 'Issues';

  @override
  String get historyNoScansDescription =>
      'Your saved plant diagnoses will appear here after your first scan.';

  @override
  String get historyConfidence => 'Confidence';

  @override
  String get historyTimeAm => 'AM';

  @override
  String get historyFilterHealthy => 'Healthy';

  @override
  String get historyImageNotStored =>
      'The original scan image is not stored in diagnosis history.';

  @override
  String get historyEarlier => 'Earlier';

  @override
  String get historyClearSearch => 'Clear search';

  @override
  String get historyUpcoming => 'Upcoming dates';

  @override
  String get historySubtitle => 'Your saved plant diagnosis records';

  @override
  String get historyPlant => 'Plant';

  @override
  String get historyDeleteMenu => 'History deletion options';

  @override
  String get historyDeleteAll => 'Delete all scans';

  @override
  String get historySelectAll => 'Select all visible';

  @override
  String get historyDeleteAllConfirmation =>
      'Permanently delete every saved scan across all plants, including healthy and disease scans?';

  @override
  String historyDeleteSelectedConfirmation(Object count) {
    return 'Permanently delete the $count selected scan(s) across your history?';
  }

  @override
  String historyDeleteSuccess(Object count) {
    return '$count scan(s) deleted successfully.';
  }

  @override
  String get historyDeleteFailed =>
      'Could not delete the scans. Please try again.';

  @override
  String get historyTitle => 'Scan History';

  @override
  String get plantsCancel => 'Cancel';

  @override
  String get plantsSavedSuccessfully => 'Plant saved successfully.';

  @override
  String get plantsNoSearchMatches => 'No plants match your search.';

  @override
  String get plantsSaveFailed => 'Could not save the plant. Please try again.';

  @override
  String get plantsDelete => 'Delete';

  @override
  String get plantsTapForDetails => 'Tap a plant for details';

  @override
  String get plantsSpeciesRequired => 'Enter the plant species.';

  @override
  String get plantsNameHint => 'e.g. Tomato Roma';

  @override
  String get plantsLoadFailed =>
      'Unable to load your plants. Please try again.';

  @override
  String get plantsTitle => 'My Plants';

  @override
  String get plantsDeletedSuccessfully =>
      'Plant, diagnosis history, and treatment progress deleted.';

  @override
  String get plantsAddFirst => 'Add a plant';

  @override
  String get plantsAddDialogTitle => 'Add a plant';

  @override
  String get plantsTryAgain => 'Try again';

  @override
  String get plantsAddPlantTooltip => 'Add plant';

  @override
  String plantsAllCount(Object count) {
    return 'All $count';
  }

  @override
  String plantsAddedDate(Object date) {
    return 'Added $date';
  }

  @override
  String get plantsNameRequired => 'Enter a plant name.';

  @override
  String get plantsSearchHint => 'Search plants';

  @override
  String get plantsNameLabel => 'Plant name';

  @override
  String plantsDeleteTooltip(Object plantName) {
    return 'Delete $plantName';
  }

  @override
  String get plantsDeleteTitle => 'Delete plant?';

  @override
  String plantsSavedCount(Object count) {
    return '$count plants saved';
  }

  @override
  String get plantsViewDetails => 'View plant details';

  @override
  String get plantsClearSearch => 'Clear search';

  @override
  String plantsDeleteConfirmation(Object plantName) {
    return 'Remove \"$plantName\", its diagnosis history, and all saved treatment progress?';
  }

  @override
  String get plantsSpeciesLabel => 'Species';

  @override
  String get plantsEmptyGarden =>
      'Your garden starts here. Add your first plant to keep track of it.';

  @override
  String get plantsDeleteFailed =>
      'Deletion could not be completed. Some associated data may already have been removed. Please try again.';

  @override
  String get plantsSpeciesHint => 'e.g. Tomato';

  @override
  String get plantDetailSelectScans => 'Select scans to delete';

  @override
  String get plantDetailSelectAll => 'Select all';

  @override
  String plantDetailSelectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get plantDetailDeleteSelected => 'Delete selected';

  @override
  String get plantDetailDeleteTitle => 'Delete selected scans?';

  @override
  String plantDetailDeleteConfirmation(Object count) {
    return 'Are you sure you want to permanently delete $count selected scan(s) for this plant?';
  }

  @override
  String plantDetailDeleteSuccess(Object count) {
    return '$count scan(s) deleted.';
  }

  @override
  String get plantDetailDeleteFailed =>
      'Could not delete selected scans. Please try again.';

  @override
  String get plantDetailTitle => 'Plant Details';

  @override
  String get plantDetailLoadFailed =>
      'Unable to load this plant\'s diagnosis history.';

  @override
  String get plantDetailNotDiagnosed => 'Not diagnosed yet';

  @override
  String get plantDetailLatestHealthy => 'Latest result: Healthy';

  @override
  String plantDetailLatestResult(Object result) {
    return 'Latest result: $result';
  }

  @override
  String get plantDetailTotalScans => 'Total scans';

  @override
  String get plantDetailAddedOn => 'Added on';

  @override
  String get plantDetailLatestDiagnosis => 'Latest diagnosis';

  @override
  String get plantDetailTryAgain => 'Try again';

  @override
  String get plantDetailNoDiagnosis =>
      'No diagnosis has been recorded for this plant yet. Scan it to get your first result.';

  @override
  String get plantDetailHistory => 'Diagnosis history';

  @override
  String plantDetailRecordCount(Object count) {
    return '$count records';
  }

  @override
  String plantDetailRecordCountSingular(Object count) {
    return '$count record';
  }

  @override
  String get plantDetailHistoryUnavailable =>
      'Diagnosis history is currently unavailable.';

  @override
  String get plantDetailHistoryEmpty =>
      'Your scans for this plant will appear here.';

  @override
  String get plantDetailScanButton => 'Scan This Plant';

  @override
  String plantDetailModelScore(Object confidence) {
    return '$confidence% model score';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Account and plant resources';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileGuestAccount => 'Guest account';

  @override
  String get profileUser => 'PlantPulse User';

  @override
  String get profileEmailUnavailable => 'Email not available';

  @override
  String get profilePlants => 'Plants';

  @override
  String get profileScans => 'Scans';

  @override
  String get profileScanHistory => 'Scan history';

  @override
  String get profileAskExpert => 'Ask AI Assistant';

  @override
  String get profileSettingsPrivacy => 'Settings';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get settingsSignOutDescription =>
      'Sign out without deleting your account or data.';

  @override
  String get settingsDeactivateAccount => 'Deactivate Account';

  @override
  String get settingsDeactivateAccountDescription =>
      'Temporarily unavailable until secure backend support is added.';

  @override
  String get profileSigningOut => 'Signing out...';

  @override
  String get profileAuthUnavailable =>
      'Authentication is unavailable. Please try again.';

  @override
  String get profileSignOutFailed => 'Unable to sign out. Please try again.';

  @override
  String get profileCleanupWarning =>
      'Signed out, but local session cleanup needs attention.';

  @override
  String get treatmentTitle => 'Treatment Plan';

  @override
  String get treatmentProgress => 'Plan progress';

  @override
  String treatmentStepsCompleted(Object completed, Object total) {
    return '$completed of $total steps completed';
  }

  @override
  String get treatmentStepsCompletedDescription =>
      'Number of completed treatment steps';

  @override
  String get treatmentStartPlan => 'Start plan';

  @override
  String get treatmentPlanStarted => 'Plan started';

  @override
  String get treatmentPlanStartedMessage =>
      'Treatment checklist started. Track each step here.';

  @override
  String get treatmentSaveFailed =>
      'Could not save treatment progress on this device.';

  @override
  String get treatmentSessionOnly =>
      'This checklist is not linked to a saved plant. Progress will only be available during this session.';

  @override
  String get treatmentSafetyNotice =>
      'This plan is general guidance based on an AI label, not a confirmed diagnosis. Verify symptoms before using pesticides or removing a plant.';

  @override
  String get treatmentGeneralNotice =>
      'These are general plant-care steps, not a disease-specific treatment plan. Confirm the plant condition before taking corrective action.';

  @override
  String get treatmentGeneralTitle => 'General Plant Care';

  @override
  String get treatmentGeneralDescription =>
      'No AI prediction was supplied. Follow these general inspection steps rather than disease-specific treatment.';

  @override
  String get treatmentUnsupportedDescription =>
      'A specific care plan is not available for this model label. Confirm the result before applying a treatment.';

  @override
  String get treatmentToday => 'Today';

  @override
  String get treatmentDay3 => 'Day 3';

  @override
  String get treatmentDay7 => 'Day 7';

  @override
  String get treatmentPromptly => 'Promptly';

  @override
  String get treatmentFollowUp => 'Follow-up';

  @override
  String get treatmentDaily => 'Daily';

  @override
  String get treatmentWeekly => 'Weekly';

  @override
  String get treatmentAsNeeded => 'As needed';

  @override
  String get treatmentBacterialSpotTitle => 'Bacterial Spot';

  @override
  String get treatmentBacterialSpotDescription =>
      'Reduce leaf wetness and limit the spread of suspected infection.';

  @override
  String get treatmentBacterialSpotStep1 =>
      'Avoid overhead watering and wet foliage';

  @override
  String get treatmentBacterialSpotStep2 =>
      'Clean tools before using them on another plant';

  @override
  String get treatmentBacterialSpotStep3 =>
      'Inspect new growth for spreading spots';

  @override
  String get treatmentBacterialSpotStep4 =>
      'Seek local agricultural advice if symptoms spread';

  @override
  String get treatmentEarlyBlightTitle => 'Early Blight';

  @override
  String get treatmentEarlyBlightDescription =>
      'Improve growing conditions and monitor affected foliage.';

  @override
  String get treatmentEarlyBlightStep1 =>
      'Inspect lower leaves for spreading lesions';

  @override
  String get treatmentEarlyBlightStep2 =>
      'Improve airflow and avoid wetting the leaves';

  @override
  String get treatmentEarlyBlightStep3 =>
      'Remove severely affected leaves if appropriate';

  @override
  String get treatmentEarlyBlightStep4 =>
      'Rescan the plant and compare symptoms';

  @override
  String get treatmentLateBlightTitle => 'Late Blight';

  @override
  String get treatmentLateBlightDescription =>
      'Act promptly if symptoms are consistent with late blight, which can spread rapidly in favorable conditions.';

  @override
  String get treatmentLateBlightStep1 =>
      'Separate the affected plant where practical';

  @override
  String get treatmentLateBlightStep2 =>
      'Avoid overhead watering and handling wet leaves';

  @override
  String get treatmentLateBlightStep3 =>
      'Contact a local agricultural extension specialist';

  @override
  String get treatmentLateBlightStep4 =>
      'Check nearby tomato plants for similar symptoms';

  @override
  String get treatmentLeafMoldTitle => 'Leaf Mold';

  @override
  String get treatmentLeafMoldDescription =>
      'Leaf mold is often favored by humid conditions and poor airflow.';

  @override
  String get treatmentLeafMoldStep1 => 'Improve ventilation around the foliage';

  @override
  String get treatmentLeafMoldStep2 =>
      'Water near the soil rather than over the leaves';

  @override
  String get treatmentLeafMoldStep3 =>
      'Check leaf undersides for additional symptoms';

  @override
  String get treatmentLeafMoldStep4 =>
      'Recheck the plant and review humidity conditions';

  @override
  String get treatmentSeptoriaTitle => 'Septoria Leaf Spot';

  @override
  String get treatmentSeptoriaDescription =>
      'Reduce splash dispersal and monitor the lower foliage.';

  @override
  String get treatmentSeptoriaStep1 =>
      'Avoid splashing soil or water onto the leaves';

  @override
  String get treatmentSeptoriaStep2 =>
      'Remove severely affected lower leaves if appropriate';

  @override
  String get treatmentSeptoriaStep3 => 'Inspect nearby leaves for new spots';

  @override
  String get treatmentSeptoriaStep4 => 'Rescan and review symptom progression';

  @override
  String get treatmentSpiderMitesTitle => 'Spider Mites';

  @override
  String get treatmentSpiderMitesDescription =>
      'Look for fine webbing and tiny mites before choosing a treatment.';

  @override
  String get treatmentSpiderMitesStep1 =>
      'Inspect leaf undersides for mites and fine webbing';

  @override
  String get treatmentSpiderMitesStep2 =>
      'Check neighboring plants for similar damage';

  @override
  String get treatmentSpiderMitesStep3 =>
      'Reinspect affected leaves for active mites';

  @override
  String get treatmentSpiderMitesStep4 =>
      'Seek locally appropriate pest-control advice if needed';

  @override
  String get treatmentTargetSpotTitle => 'Target Spot';

  @override
  String get treatmentTargetSpotDescription =>
      'Monitor leaf lesions and reduce prolonged leaf wetness.';

  @override
  String get treatmentTargetSpotStep1 =>
      'Inspect leaves for circular or target-like lesions';

  @override
  String get treatmentTargetSpotStep2 =>
      'Improve airflow and avoid overhead irrigation';

  @override
  String get treatmentTargetSpotStep3 =>
      'Check whether lesions are appearing on new leaves';

  @override
  String get treatmentTargetSpotStep4 =>
      'Seek expert advice if the symptoms continue to spread';

  @override
  String get treatmentYellowLeafCurlTitle => 'Yellow Leaf Curl Virus';

  @override
  String get treatmentYellowLeafCurlDescription =>
      'Suspected viral disease requires careful inspection and management of possible whitefly vectors.';

  @override
  String get treatmentYellowLeafCurlStep1 =>
      'Inspect leaves for curling, yellowing and stunted growth';

  @override
  String get treatmentYellowLeafCurlStep2 =>
      'Check the undersides of leaves for whiteflies';

  @override
  String get treatmentYellowLeafCurlStep3 =>
      'Monitor nearby plants for similar symptoms';

  @override
  String get treatmentYellowLeafCurlStep4 =>
      'Ask an agricultural specialist about confirmation and control';

  @override
  String get treatmentMosaicVirusTitle => 'Tomato Mosaic Virus';

  @override
  String get treatmentMosaicVirusDescription =>
      'There is no curative treatment for an established viral infection. Confirm the diagnosis before removing a plant.';

  @override
  String get treatmentMosaicVirusStep1 =>
      'Clean hands and tools after handling the suspect plant';

  @override
  String get treatmentMosaicVirusStep2 =>
      'Avoid transferring sap between tomato plants';

  @override
  String get treatmentMosaicVirusStep3 =>
      'Inspect nearby plants for mosaic patterns or distortion';

  @override
  String get treatmentMosaicVirusStep4 =>
      'Seek expert confirmation and locally appropriate guidance';

  @override
  String get treatmentHealthyTitle => 'Healthy Tomato Leaf';

  @override
  String get treatmentHealthyDescription =>
      'The model classified the image as healthy. Continue routine care and monitor the plant for changes.';

  @override
  String get treatmentHealthyStep1 =>
      'Check the plant for visible changes or pests';

  @override
  String get treatmentHealthyStep2 =>
      'Water according to the plant and soil needs';

  @override
  String get treatmentHealthyStep3 =>
      'Inspect new growth and the undersides of leaves';

  @override
  String get treatmentHealthyStep4 => 'Repeat the scan if symptoms appear';

  @override
  String get treatmentGeneralStep1 =>
      'Inspect the leaf and photograph visible symptoms';

  @override
  String get treatmentGeneralStep2 =>
      'Keep tools clean and avoid handling wet foliage';

  @override
  String get treatmentGeneralStep3 =>
      'Recheck the plant for changes in symptoms';

  @override
  String get treatmentGeneralStep4 => 'Take a new scan and compare the results';

  @override
  String get diagnosticModelSubtitle => 'PlantPulse Diagnostic Model';

  @override
  String get navHome => 'Home';

  @override
  String get navPlants => 'Plants';

  @override
  String get navScan => 'Scan';

  @override
  String get navAssistant => 'PlantDoctor';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String get splashTagline => 'PLANT HEALTH  •  PRIVACY  •  CARE';

  @override
  String get splashSubtitle => 'AI crop health, made simple';

  @override
  String get splashPreparing => 'Preparing your experience';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get cameraPermissionTitle => 'Camera permission';

  @override
  String get cameraPermissionMessage =>
      'PlantPulse needs camera access to take a photo of your plant. You can still choose an existing photo from your gallery.';

  @override
  String get cameraPermissionPermanentlyDeniedMessage =>
      'Camera access is blocked for PlantPulse. Open app settings and allow camera access if you want to take plant photos.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get reminderNotificationsSubtitle =>
      'Enable notifications for your plant-care reminders.';

  @override
  String get reminderNotificationsEnabled =>
      'Plant-care notifications are enabled.';

  @override
  String get reminderNotificationsDisabled =>
      'Plant-care notifications are disabled.';

  @override
  String get reminderPermissionDenied =>
      'Notification permission is denied. Allow notifications in app settings to receive reminders.';

  @override
  String get reminderSettingsTitle => 'Notification permission';

  @override
  String get remindersTitle => 'Plant care reminders';

  @override
  String get remindersSubtitle => 'Keep track of your plant care schedule.';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get noReminders =>
      'No reminders yet. Add one to stay on top of plant care.';

  @override
  String get reminderPlant => 'Select plant';

  @override
  String get reminderType => 'Reminder type';

  @override
  String get reminderWatering => 'Watering';

  @override
  String get reminderTreatment => 'Treatment';

  @override
  String get reminderCheckup => 'Checkup';

  @override
  String get reminderFollowUp => 'Follow-up';

  @override
  String get reminderTitle => 'Title';

  @override
  String get reminderNotes => 'Notes (optional)';

  @override
  String get reminderDate => 'Date';

  @override
  String get reminderTime => 'Time';

  @override
  String get saveReminder => 'Save reminder';

  @override
  String get reminderComplete => 'Mark as complete';

  @override
  String get reminderCompleted => 'Completed';

  @override
  String get reminderDelete => 'Delete reminder';

  @override
  String get reminderSaved => 'Reminder saved.';

  @override
  String get reminderSaveFailed => 'Could not save the reminder.';

  @override
  String get reminderPastDate => 'Choose a future date and time.';

  @override
  String get reminderSelectPlant => 'Please select a plant.';

  @override
  String get reminderPending => 'Upcoming reminders';

  @override
  String get reminderHistory => 'Completed reminders';

  @override
  String get reminderCancel => 'Cancel';

  @override
  String get diagnosisTypicalSymptomsTitle => 'Typical Signs for This Result';

  @override
  String get diagnosisTypicalSymptomsNote =>
      'These are common signs associated with this AI result. They were not individually recorded for this scan. Inspect the plant to verify them.';

  @override
  String get diagnosisSymptomsBacterialSpot =>
      'Small dark, water-soaked leaf spots|Yellow halos around spots|Yellowing or dropping leaves';

  @override
  String get diagnosisSymptomsEarlyBlight =>
      'Brown circular spots with concentric rings|Yellowing around affected areas|Older, lower leaves affected first';

  @override
  String get diagnosisSymptomsLateBlight =>
      'Irregular dark, water-soaked patches|White fuzzy growth may appear underneath leaves in humid conditions|Rapid browning and wilting';

  @override
  String get diagnosisSymptomsLeafMold =>
      'Pale green or yellow patches on upper leaf surfaces|Olive-green or brown velvety growth underneath leaves|Leaf curling or drying';

  @override
  String get diagnosisSymptomsSeptoria =>
      'Many small circular spots with dark edges|Pale or grey centers with tiny dark specks|Yellowing of lower leaves';

  @override
  String get diagnosisSymptomsSpiderMites =>
      'Fine pale speckles across leaves|Fine webbing, especially underneath leaves|Bronzing, yellowing, or drying foliage';

  @override
  String get diagnosisSymptomsTargetSpot =>
      'Circular brown leaf lesions with ring patterns|Yellow halos around lesions|Leaf yellowing and premature leaf drop';

  @override
  String get diagnosisSymptomsYellowLeafCurl =>
      'Upward curling of leaves|Yellowing along leaf margins or between veins|Stunted growth and reduced fruit production';

  @override
  String get diagnosisSymptomsMosaicVirus =>
      'Mottled light and dark green leaf patterns|Distorted or curled leaves|Stunted plant growth';

  @override
  String get diagnosisSymptomsHealthy =>
      'No obvious disease-related leaf spots or lesions|Generally even green leaf color|Normal leaf shape and growth';

  @override
  String get diagnosisPlantDisease => 'Plant disease';

  @override
  String get diagnosisHealthyLeaf => 'Healthy Leaf';

  @override
  String get diagnosisNone => 'None';

  @override
  String get diagnosisNotSpecified => 'Not specified';

  @override
  String get diagnosisSymptomsLabel => 'Symptoms:';

  @override
  String get diagnosisTomato => 'Tomato';

  @override
  String get diagnosisNoneAvailable => 'No symptoms available';

  @override
  String get diagnosisPlantDoctorGuidance =>
      'Need help with this disease? Communicate with PlantDoctor for further guidance.';

  @override
  String diagnosisReminderTitle(String diseaseName) {
    return 'Treat $diseaseName';
  }

  @override
  String diagnosisReminderNotes(String diseaseName) {
    return 'Treatment follow-up for $diseaseName.';
  }

  @override
  String get homeMorningGreeting => 'Good morning,';

  @override
  String get homeAfternoonGreeting => 'Good afternoon,';

  @override
  String get homeEveningGreeting => 'Good evening,';

  @override
  String get homeFallbackName => 'Plant Lover!';

  @override
  String get homeHeroSubtitle => 'A healthier garden starts with you.';

  @override
  String get homeTasksDue => 'Tasks due';

  @override
  String get homeScanButtonTitle => 'Scan a Plant';

  @override
  String get homeScanButtonSubtitle => 'Identify a plant and check its health';

  @override
  String get homeExploreGarden => 'Explore Your Garden';

  @override
  String get homeGardenLife => 'Garden Life';

  @override
  String get homeFindCalm => 'Find Calm';

  @override
  String get homeGrowGreen => 'Grow Green';

  @override
  String get homeCareTasksTitle => 'Today\'s Care Tasks';

  @override
  String get homeCareTasksSubtitle => 'A little care goes a long way';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeGardenCaughtUp => 'Your garden is all caught up!';

  @override
  String get homeNoTasksToday => 'No care tasks scheduled for today.';

  @override
  String get homeAddReminderAction => 'Add a reminder';

  @override
  String get homeOverdue => 'Overdue';

  @override
  String get homeSnoozeTooltip => 'Snooze for one hour';

  @override
  String get homeMarkDoneTooltip => 'Mark as done';

  @override
  String get homeRetry => 'Retry';

  @override
  String get homeLoadError => 'Your garden data could not be loaded.';

  @override
  String get homeCareComplete => 'Care task marked as complete.';

  @override
  String get homeReminderUpdateFailed => 'Could not update this reminder.';

  @override
  String get homeReminderSnoozed => 'Reminder snoozed for one hour.';

  @override
  String get homeReminderSnoozeFailed => 'Could not snooze this reminder.';

  @override
  String get reminderNotificationPermissionMessage =>
      'PlantPulse notifications are disabled. Open Android app settings and enable notifications to receive reminders.';

  @override
  String get reminderNotificationPermissionTitle =>
      'Notification permission needed';

  @override
  String get reminderExactAlarmMessage =>
      'To receive reminders close to their scheduled time, allow PlantPulse under Android Settings > Alarms & reminders. If you skip this, reminders will still work, but Android may delay them.';

  @override
  String get reminderSavedExactAlarmDisabled =>
      'Reminder saved. Android may delay its notification because exact-alarm access is disabled.';

  @override
  String get reminderSavedNotificationsDisabled =>
      'Reminder saved, but notifications are disabled. Enable them in Android app settings.';

  @override
  String get reminderNotNow => 'Not now';

  @override
  String get reminderExactAlarmTitle => 'More accurate reminders';

  @override
  String get reminderEnabledExactAlarmDisabled =>
      'Reminders are enabled, but Android may deliver them later because exact-alarm access is off.';

  @override
  String get reminderNotificationSetupFailed =>
      'Reminder may have been saved, but notification setup failed.';
}
