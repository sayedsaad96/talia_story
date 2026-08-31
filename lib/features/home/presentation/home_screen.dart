import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/models/series.dart';
import '../../../content/models/story.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/placeholder_art.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/story_card.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/home_cubit.dart';
import '../domain/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) return const LoadingView();
          if (state is HomeError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<HomeCubit>().load(),
            );
          }
          final loaded = state as HomeLoaded;
          return RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(_greeting(l10n, loaded.daypart), style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                if (loaded.storyOfTheDay != null) ...[
                  SectionHeader(title: l10n.homeStoryOfTheDay),
                  _HeroStoryCard(
                    story: loaded.storyOfTheDay!,
                    isFavorite: loaded.favoriteIds.contains(loaded.storyOfTheDay!.id),
                    onTap: () => context.push('/story/${loaded.storyOfTheDay!.id}'),
                  ),
                  const SizedBox(height: 24),
                ],
                if (loaded.continueReading.isNotEmpty) ...[
                  SectionHeader(title: l10n.homeContinueReading),
                  _StoryRow(
                    stories: loaded.continueReading,
                    favoriteIds: loaded.favoriteIds,
                    seriesById: loaded.seriesById,
                  ),
                  const SizedBox(height: 24),
                ],
                if (loaded.featuredSeries.isNotEmpty) ...[
                  SectionHeader(
                    title: l10n.homeFeaturedSeries,
                    onSeeAll: () => context.go('/library'),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: loaded.featuredSeries.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final series = loaded.featuredSeries[index];
                        return _SeriesChipCard(
                          title: series.title,
                          seedKey: series.heroAsset,
                          accentColor: AppColors.seriesAccent(series.accentColorHex),
                          onTap: () => context.push('/series/${series.id}'),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (loaded.shortBeforeBed.isNotEmpty) ...[
                  SectionHeader(title: l10n.homeShortBeforeBed),
                  _StoryRow(
                    stories: loaded.shortBeforeBed,
                    favoriteIds: loaded.favoriteIds,
                    seriesById: loaded.seriesById,
                  ),
                  const SizedBox(height: 24),
                ],
                if (loaded.newIssue.isNotEmpty) ...[
                  SectionHeader(title: l10n.homeNewIssue),
                  _StoryRow(
                    stories: loaded.newIssue,
                    favoriteIds: loaded.favoriteIds,
                    seriesById: loaded.seriesById,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _greeting(AppLocalizations l10n, Daypart daypart) {
    switch (daypart) {
      case Daypart.morning:
        return l10n.homeGreetingMorning;
      case Daypart.afternoon:
        return l10n.homeGreetingAfternoon;
      case Daypart.evening:
        return l10n.homeGreetingEvening;
      case Daypart.night:
        return l10n.homeGreetingNight;
    }
  }
}

class _HeroStoryCard extends StatelessWidget {
  const _HeroStoryCard({
    required this.story,
    required this.isFavorite,
    required this.onTap,
  });

  final Story story;
  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: story.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceholderArt(
                seedKey: story.coverAsset,
                accentColor: AppColors.terracotta,
                borderRadius: 24,
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    story.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({
    required this.stories,
    required this.favoriteIds,
    required this.seriesById,
  });

  final List<Story> stories;
  final Set<String> favoriteIds;
  final Map<String, Series> seriesById;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final story = stories[index];
          return StoryCard(
            story: story,
            series: seriesById[story.seriesId],
            isFavorite: favoriteIds.contains(story.id),
            onTap: () => context.push('/story/${story.id}'),
          );
        },
      ),
    );
  }
}

class _SeriesChipCard extends StatelessWidget {
  const _SeriesChipCard({
    required this.title,
    required this.seedKey,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String seedKey;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: accentColor, child: const Icon(Icons.groups_rounded, color: Colors.white)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
