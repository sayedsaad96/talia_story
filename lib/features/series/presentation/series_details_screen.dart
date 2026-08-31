import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/placeholder_art.dart';
import '../../../core/widgets/story_card.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/series_details_cubit.dart';
import '../domain/series_state.dart';

class SeriesDetailsScreen extends StatelessWidget {
  const SeriesDetailsScreen({super.key, required this.seriesId});

  final String seriesId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SeriesDetailsCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(seriesId),
      child: _SeriesDetailsView(seriesId: seriesId),
    );
  }
}

class _SeriesDetailsView extends StatelessWidget {
  const _SeriesDetailsView({required this.seriesId});

  final String seriesId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: BlocBuilder<SeriesDetailsCubit, SeriesDetailsState>(
        builder: (context, state) {
          if (state is SeriesDetailsLoading) return const LoadingView();
          if (state is SeriesDetailsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<SeriesDetailsCubit>().load(seriesId),
            );
          }
          final loaded = state as SeriesDetailsLoaded;
          final accent = AppColors.seriesAccent(loaded.series.accentColorHex);
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: PlaceholderArt(
                    seedKey: loaded.series.heroAsset,
                    accentColor: accent,
                    icon: Icons.groups_rounded,
                    borderRadius: 0,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(loaded.series.title, style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 8),
                    Text(loaded.series.tagline, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Text(loaded.series.description, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 20),
                    Text(l10n.seriesPageStories, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final story = loaded.stories[index];
                      return StoryCard(
                        story: story,
                        series: loaded.series,
                        isFavorite: loaded.favoriteIds.contains(story.id),
                        width: double.infinity,
                        onTap: () => context.push('/story/${story.id}'),
                      );
                    },
                    childCount: loaded.stories.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          );
        },
      ),
    );
  }
}
