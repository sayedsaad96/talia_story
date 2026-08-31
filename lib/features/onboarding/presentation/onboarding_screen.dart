import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/models/age_band.dart';
import '../../../core/widgets/placeholder_art.dart';
import '../../../user/models/language_preference.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/onboarding_cubit.dart';
import '../domain/onboarding_state.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OnboardingCubit(context.read<UserStateRepository>()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OnboardingCubit, OnboardingState>(
          builder: (context, state) {
            return Column(
              children: [
                _StepIndicator(step: state.step),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _stepContent(context, state),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _stepContent(BuildContext context, OnboardingState state) {
    switch (state.step) {
      case 0:
        return const _WelcomeStep(key: ValueKey('welcome'));
      case 1:
        return _AgeStep(key: const ValueKey('age'), state: state);
      case 2:
        return _LanguageStep(key: const ValueKey('language'), state: state);
      default:
        return const _ReadyStep(key: ValueKey('ready'));
    }
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(OnboardingState.totalSteps, (i) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? AppColors.terracotta : AppColors.divider,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Expanded(
            child: PlaceholderArt(
              seedKey: 'onboarding_welcome',
              accentColor: AppColors.terracotta,
              icon: Icons.family_restroom_rounded,
              borderRadius: 28,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l10n.onboardingWelcomeTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.read<OnboardingCubit>().next(),
              child: Text(l10n.onboardingWelcomeCta),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeStep extends StatelessWidget {
  const _AgeStep({super.key, required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <(AgeBand, String)>[
      (AgeBand.age4to5, l10n.ageBand4to5),
      (AgeBand.age6to7, l10n.ageBand6to7),
      (AgeBand.age8plus, l10n.ageBand8plus),
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.onboardingAgeTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l10n.onboardingAgeSubtitle, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ChoiceCard(
                label: option.$2,
                selected: state.ageBand == option.$1,
                onTap: () => context.read<OnboardingCubit>().selectAge(option.$1),
              ),
            ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.read<OnboardingCubit>().next(),
              child: Text(l10n.onboardingContinue),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageStep extends StatelessWidget {
  const _LanguageStep({super.key, required this.state});

  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <(LanguagePreference, String, String)>[
      (
        LanguagePreference.egyptianArabic,
        l10n.onboardingLanguageEgyptianTitle,
        l10n.onboardingLanguageEgyptianSubtitle,
      ),
      (
        LanguagePreference.msa,
        l10n.onboardingLanguageMsaTitle,
        l10n.onboardingLanguageMsaSubtitle,
      ),
      (
        LanguagePreference.both,
        l10n.onboardingLanguageBothTitle,
        l10n.onboardingLanguageBothSubtitle,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.onboardingLanguageTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l10n.onboardingLanguageSubtitle, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ChoiceCard(
                label: option.$2,
                subtitle: option.$3,
                selected: state.languagePreference == option.$1,
                onTap: () => context.read<OnboardingCubit>().selectLanguage(option.$1),
              ),
            ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.read<OnboardingCubit>().next(),
              child: Text(l10n.onboardingContinue),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyStep extends StatelessWidget {
  const _ReadyStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Expanded(
            child: PlaceholderArt(
              seedKey: 'onboarding_ready',
              accentColor: AppColors.teal,
              icon: Icons.celebration_rounded,
              borderRadius: 28,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l10n.onboardingReadyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await context.read<OnboardingCubit>().complete();
                if (context.mounted) context.go('/home');
              },
              child: Text(l10n.onboardingReadyCta),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.terracotta.withValues(alpha: 0.12) : AppColors.paper,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? AppColors.terracotta : AppColors.softBrown,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.titleLarge),
                    if (subtitle != null)
                      Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
