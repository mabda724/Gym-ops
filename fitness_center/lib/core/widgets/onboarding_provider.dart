import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/onboarding_data.dart';
import '../services/onboarding_service.dart';

class OnboardingState {
  final bool isActive;
  final OnboardingTutorial? currentTutorial;
  final int currentStep;
  final bool isDark;
  final Map<OnboardingTutorial, bool> completedTutorials;
  final bool globalDontShow;

  const OnboardingState({
    this.isActive = false,
    this.currentTutorial,
    this.currentStep = 0,
    this.isDark = true,
    this.completedTutorials = const {},
    this.globalDontShow = false,
  });

  OnboardingState copyWith({
    bool? isActive,
    OnboardingTutorial? currentTutorial,
    int? currentStep,
    bool? isDark,
    Map<OnboardingTutorial, bool>? completedTutorials,
    bool? globalDontShow,
  }) {
    return OnboardingState(
      isActive: isActive ?? this.isActive,
      currentTutorial: currentTutorial ?? this.currentTutorial,
      currentStep: currentStep ?? this.currentStep,
      isDark: isDark ?? this.isDark,
      completedTutorials: completedTutorials ?? this.completedTutorials,
      globalDontShow: globalDontShow ?? this.globalDontShow,
    );
  }

  List<OnboardingStep> get currentSteps {
    if (currentTutorial == null) return [];
    return OnboardingData.tutorials[currentTutorial!] ?? [];
  }

  bool get isLastStep =>
      currentTutorial != null &&
      currentStep >= currentSteps.length - 1;

  bool get isFirstStep => currentStep == 0;
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState()) {
    _loadState();
  }

  Future<void> _loadState() async {
    final globalDontShow = await OnboardingService.isGlobalDontShow();
    final completed = <OnboardingTutorial, bool>{};
    for (final tutorial in OnboardingTutorial.values) {
      completed[tutorial] = await OnboardingService.isTutorialCompleted(tutorial);
    }
    state = state.copyWith(
      completedTutorials: completed,
      globalDontShow: globalDontShow,
    );
  }

  void startTutorial(OnboardingTutorial tutorial) {
    final steps = OnboardingData.tutorials[tutorial] ?? [];
    state = state.copyWith(
      isActive: true,
      currentTutorial: tutorial,
      currentStep: 0,
    );
  }

  void nextStep() {
    if (state.currentTutorial == null) return;
    final steps = state.currentSteps;
    if (state.currentStep < steps.length - 1) {
      OnboardingService.markStepCompleted(
          state.currentTutorial!, state.currentStep);
      state = state.copyWith(currentStep: state.currentStep + 1);
    } else {
      completeTutorial();
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void skipTutorial() {
    if (state.currentTutorial != null) {
      OnboardingService.markTutorialCompleted(state.currentTutorial!);
      _updateCompleted(state.currentTutorial!, true);
    }
    state = state.copyWith(
      isActive: false,
      currentTutorial: null,
      currentStep: 0,
    );
  }

  void completeTutorial() {
    if (state.currentTutorial != null) {
      OnboardingService.markTutorialCompleted(state.currentTutorial!);
      _updateCompleted(state.currentTutorial!, true);
    }
    state = state.copyWith(
      isActive: false,
      currentTutorial: null,
      currentStep: 0,
    );
  }

  void dismissTutorial() {
    state = state.copyWith(
      isActive: false,
      currentTutorial: null,
      currentStep: 0,
    );
  }

  void setDontShowAgain(bool value) {
    OnboardingService.setGlobalDontShow(value);
    state = state.copyWith(
      globalDontShow: value,
      isActive: false,
      currentTutorial: null,
      currentStep: 0,
    );
  }

  void setDarkMode(bool isDark) {
    state = state.copyWith(isDark: isDark);
  }

  void _updateCompleted(OnboardingTutorial tutorial, bool value) {
    final updated = Map<OnboardingTutorial, bool>.from(
        state.completedTutorials);
    updated[tutorial] = value;
    state = state.copyWith(completedTutorials: updated);
  }

  Future<void> resetTutorial(OnboardingTutorial tutorial) async {
    await OnboardingService.resetTutorial(tutorial);
    _updateCompleted(tutorial, false);
  }

  Future<void> resetAllTutorials() async {
    await OnboardingService.resetAllTutorials();
    final completed = <OnboardingTutorial, bool>{};
    for (final tutorial in OnboardingTutorial.values) {
      completed[tutorial] = false;
    }
    state = state.copyWith(
      completedTutorials: completed,
      globalDontShow: false,
    );
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>(
  (ref) => OnboardingNotifier(),
);
