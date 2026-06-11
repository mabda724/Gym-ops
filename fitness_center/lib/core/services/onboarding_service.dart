import 'package:shared_preferences/shared_preferences.dart';
import '../config/onboarding_data.dart';

class OnboardingService {
  static const String _prefix = 'onboarding_';
  static const String _allCompleteKey = '${_prefix}all_complete';
  static const String _globalDontShowKey = '${_prefix}global_dont_show';
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static String _tutorialKey(OnboardingTutorial tutorial) =>
      '${_prefix}${tutorial.name}';

  static String _stepKey(OnboardingTutorial tutorial, int step) =>
      '${_prefix}${tutorial.name}_step_$step';

  /// Check if a specific tutorial has been completed
  static Future<bool> isTutorialCompleted(OnboardingTutorial tutorial) async {
    final p = await prefs;
    return p.getBool(_tutorialKey(tutorial)) ?? false;
  }

  /// Mark a tutorial as completed
  static Future<void> markTutorialCompleted(OnboardingTutorial tutorial) async {
    final p = await prefs;
    await p.setBool(_tutorialKey(tutorial), true);
    await _checkAllCompleted();
  }

  /// Check if a specific step has been completed
  static Future<bool> isStepCompleted(
      OnboardingTutorial tutorial, int step) async {
    final p = await prefs;
    return p.getBool(_stepKey(tutorial, step)) ?? false;
  }

  /// Mark a specific step as completed
  static Future<void> markStepCompleted(
      OnboardingTutorial tutorial, int step) async {
    final p = await prefs;
    await p.setBool(_stepKey(tutorial, step), true);
  }

  /// Check if the user has globally opted out of all tutorials
  static Future<bool> isGlobalDontShow() async {
    final p = await prefs;
    return p.getBool(_globalDontShowKey) ?? false;
  }

  /// Set global don't show preference
  static Future<void> setGlobalDontShow(bool value) async {
    final p = await prefs;
    await p.setBool(_globalDontShowKey, value);
  }

  /// Check if all tutorials have been completed
  static Future<bool> areAllTutorialsCompleted() async {
    final p = await prefs;
    return p.getBool(_allCompleteKey) ?? false;
  }

  /// Check if user should see onboarding for a tutorial
  static Future<bool> shouldShowTutorial(OnboardingTutorial tutorial) async {
    if (await isGlobalDontShow()) return false;
    return !(await isTutorialCompleted(tutorial));
  }

  /// Get the next incomplete step index for a tutorial
  static Future<int> getNextIncompleteStep(
      OnboardingTutorial tutorial) async {
    final steps = OnboardingData.tutorials[tutorial] ?? [];
    for (int i = 0; i < steps.length; i++) {
      if (!(await isStepCompleted(tutorial, i))) return i;
    }
    return steps.length;
  }

  /// Reset a specific tutorial
  static Future<void> resetTutorial(OnboardingTutorial tutorial) async {
    final p = await prefs;
    final steps = OnboardingData.tutorials[tutorial] ?? [];
    await p.remove(_tutorialKey(tutorial));
    for (int i = 0; i < steps.length; i++) {
      await p.remove(_stepKey(tutorial, i));
    }
    await p.setBool(_allCompleteKey, false);
  }

  /// Reset all tutorials
  static Future<void> resetAllTutorials() async {
    final p = await prefs;
    final keys = p.getKeys().where((k) => k.startsWith(_prefix));
    for (final key in keys) {
      await p.remove(key);
    }
  }

  /// Get completion stats
  static Future<Map<String, dynamic>> getCompletionStats() async {
    final tutorials = OnboardingTutorial.values;
    int completed = 0;
    int total = tutorials.length;
    Map<String, bool> status = {};

    for (final tutorial in tutorials) {
      final isCompleted = await isTutorialCompleted(tutorial);
      status[OnboardingData.getTutorialName(tutorial)] = isCompleted;
      if (isCompleted) completed++;
    }

    return {
      'completed': completed,
      'total': total,
      'percentage': total > 0 ? (completed / total * 100).round() : 0,
      'status': status,
    };
  }

  /// Check and update the "all completed" flag
  static Future<void> _checkAllCompleted() async {
    final tutorials = OnboardingTutorial.values;
    bool allDone = true;
    for (final tutorial in tutorials) {
      if (!(await isTutorialCompleted(tutorial))) {
        allDone = false;
        break;
      }
    }
    final p = await prefs;
    await p.setBool(_allCompleteKey, allDone);
  }

  /// Get the last completed step for a tutorial (returns -1 if none)
  static Future<int> getLastCompletedStep(
      OnboardingTutorial tutorial) async {
    final steps = OnboardingData.tutorials[tutorial] ?? [];
    int lastCompleted = -1;
    for (int i = 0; i < steps.length; i++) {
      if (await isStepCompleted(tutorial, i)) {
        lastCompleted = i;
      }
    }
    return lastCompleted;
  }
}
