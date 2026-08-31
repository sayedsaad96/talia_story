import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../user/models/story_feedback.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/story_complete_cubit.dart';
import '../domain/story_complete_state.dart';

class StoryCompleteScreen extends StatelessWidget {
  const StoryCompleteScreen({super.key, required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StoryCompleteCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(storyId),
      child: _StoryCompleteView(storyId: storyId),
    );
  }
}

class _StoryCompleteView extends StatelessWidget {
  const _StoryCompleteView({required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<StoryCompleteCubit, StoryCompleteState>(
          builder: (context, state) {
            if (state is StoryCompleteLoading) return const LoadingView();
            if (state is StoryCompleteError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<StoryCompleteCubit>().load(storyId),
              );
            }
            final loaded = state as StoryCompleteLoaded;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.storyCompleteTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 24),
                  _QuestionCard(
                    title: l10n.storyCompleteQuestionTitle,
                    question: loaded.story.endQuestion,
                  ),
                  if (loaded.story.activity != null) ...[
                    const SizedBox(height: 16),
                    _ActivityCard(prompt: loaded.story.activity!.prompt),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    l10n.storyCompleteFeedbackTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FeedbackButton(
                        emoji: '❤️',
                        label: l10n.storyCompleteFeedbackLoved,
                        selected: loaded.feedback == StoryFeedback.loved,
                        onTap: () => context.read<StoryCompleteCubit>().setFeedback(StoryFeedback.loved),
                      ),
                      const SizedBox(width: 12),
                      _FeedbackButton(
                        emoji: '🙂',
                        label: l10n.storyCompleteFeedbackOkay,
                        selected: loaded.feedback == StoryFeedback.okay,
                        onTap: () => context.read<StoryCompleteCubit>().setFeedback(StoryFeedback.okay),
                      ),
                      const SizedBox(width: 12),
                      _FeedbackButton(
                        emoji: '😐',
                        label: l10n.storyCompleteFeedbackNotForUs,
                        selected: loaded.feedback == StoryFeedback.notForUs,
                        onTap: () =>
                            context.read<StoryCompleteCubit>().setFeedback(StoryFeedback.notForUs),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await context.read<StoryCompleteCubit>().replay();
                      if (context.mounted) context.pushReplacement('/reader/${loaded.story.id}');
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(l10n.storyCompleteReplay),
                  ),
                  const SizedBox(height: 12),
                  if (loaded.relatedStory != null)
                    OutlinedButton.icon(
                      onPressed: () =>
                          context.pushReplacement('/story/${loaded.relatedStory!.id}'),
                      icon: const Icon(Icons.auto_stories_rounded),
                      label: Text(l10n.storyCompleteRelated),
                    ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: Text(l10n.storyCompleteBackHome),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.title, required this.question});

  final String title;
  final String question;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.chat_bubble_rounded, color: AppColors.teal, size: 18),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.teal)),
            ],
          ),
          const SizedBox(height: 8),
          Text(question, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.goldenrod.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.goldenrod.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.extension_rounded, color: AppColors.terracottaDark),
          const SizedBox(width: 10),
          Expanded(child: Text(prompt, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.terracotta.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.terracotta : AppColors.divider,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
