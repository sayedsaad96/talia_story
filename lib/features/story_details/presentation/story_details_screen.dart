import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/models/story_language_badge_x.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/utils/image_asset_resolver.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/language_badge.dart';
import '../../../core/widgets/placeholder_art.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/story_details_cubit.dart';
import '../domain/story_details_state.dart';

class StoryDetailsScreen extends StatelessWidget {
  const StoryDetailsScreen({super.key, required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StoryDetailsCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(storyId),
      child: _StoryDetailsView(storyId: storyId),
    );
  }
}

class _StoryDetailsView extends StatelessWidget {
  const _StoryDetailsView({required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: BlocBuilder<StoryDetailsCubit, StoryDetailsState>(
        builder: (context, state) {
          if (state is StoryDetailsLoading) return const LoadingView();
          if (state is StoryDetailsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<StoryDetailsCubit>().load(storyId),
            );
          }
          final loaded = state as StoryDetailsLoaded;
          final accent = loaded.series != null
              ? AppColors.seriesAccent(loaded.series!.accentColorHex)
              : AppColors.terracotta;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                actions: [
                  IconButton(
                    onPressed: () => context.read<StoryDetailsCubit>().toggleFavorite(),
                    icon: Icon(
                      loaded.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: loaded.isFavorite ? AppColors.error : null,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: PlaceholderArt(
                    seedKey: loaded.story.coverAsset,
                    imagePath: ImageAssetResolver.resolve(loaded.story.coverAsset),
                    accentColor: accent,
                    borderRadius: 0,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(loaded.story.title, style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LanguageBadgeChip(badge: loaded.story.languageBadge),
                        _InfoChip(icon: Icons.schedule_rounded, label: l10n.common_minutesShort(loaded.story.estimatedDuration.inMinutes)),
                        if (loaded.series != null)
                          _InfoChip(icon: Icons.groups_rounded, label: loaded.series!.title),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(loaded.story.description, style: Theme.of(context).textTheme.bodyLarge),
                    if (loaded.characters.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(l10n.storyDetailsCharacters, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final character in loaded.characters)
                            Chip(label: Text(character.name)),
                        ],
                      ),
                    ],
                    if (loaded.otherEditionStoryId != null) ...[
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () => context.pushReplacement(
                          '/story/${loaded.otherEditionStoryId}',
                        ),
                        icon: const Icon(Icons.translate_rounded),
                        label: Text(l10n.storyDetailsSwitchEdition),
                      ),
                    ],
                    const SizedBox(height: 28),
                    if (loaded.story.isComingSoon)
                      _ComingSoonNotice(label: l10n.storyDetailsComingSoon)
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => context.push('/reader/${loaded.story.id}'),
                          child: Text(
                            loaded.hasProgress ? l10n.storyDetailsContinue : l10n.storyDetailsStart,
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class _ComingSoonNotice extends StatelessWidget {
  const _ComingSoonNotice({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.divider.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(label, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
