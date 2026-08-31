import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/story_card.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/favorites_cubit.dart';
import '../domain/favorites_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FavoritesCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(),
      child: const _FavoritesView(),
    );
  }
}

class _FavoritesView extends StatelessWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state is FavoritesLoading) return const LoadingView();
          if (state is FavoritesError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<FavoritesCubit>().load(),
            );
          }
          final loaded = state as FavoritesLoaded;
          if (loaded.stories.isEmpty) {
            return EmptyView(
              title: l10n.favoritesEmptyTitle,
              subtitle: l10n.favoritesEmptySubtitle,
              icon: Icons.favorite_border_rounded,
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.68,
            ),
            itemCount: loaded.stories.length,
            itemBuilder: (context, index) {
              final story = loaded.stories[index];
              return StoryCard(
                story: story,
                series: loaded.seriesById[story.seriesId],
                isFavorite: true,
                width: double.infinity,
                onTap: () => context.push('/story/${story.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
