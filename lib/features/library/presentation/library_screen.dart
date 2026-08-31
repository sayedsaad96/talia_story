import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../content/models/age_band.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/story_card.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../../../content/models/story_language.dart';
import '../domain/duration_bucket.dart';
import '../domain/library_cubit.dart';
import '../domain/library_state.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LibraryCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(),
      child: const _LibraryView(),
    );
  }
}

class _LibraryView extends StatelessWidget {
  const _LibraryView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryTitle)),
      body: BlocBuilder<LibraryCubit, LibraryState>(
        builder: (context, state) {
          if (state is LibraryLoading) return const LoadingView();
          if (state is LibraryError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<LibraryCubit>().load(),
            );
          }
          final loaded = state as LibraryLoaded;
          return Column(
            children: [
              _FilterBar(state: loaded),
              Expanded(
                child: loaded.filteredStories.isEmpty
                    ? EmptyView(
                        title: l10n.libraryNoResults,
                        icon: Icons.filter_alt_off_rounded,
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.68,
                        ),
                        itemCount: loaded.filteredStories.length,
                        itemBuilder: (context, index) {
                          final story = loaded.filteredStories[index];
                          return StoryCard(
                            story: story,
                            series: loaded.seriesById[story.seriesId],
                            isFavorite: loaded.favoriteIds.contains(story.id),
                            width: double.infinity,
                            onTap: () => context.push('/story/${story.id}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.state});

  final LibraryLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LibraryCubit>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: l10n.libraryFilterLanguage,
                    active: state.filters.language != null,
                    onTap: () => _showLanguageSheet(context, cubit, l10n),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: l10n.libraryFilterAge,
                    active: state.filters.ageBand != null,
                    onTap: () => _showAgeSheet(context, cubit, l10n),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: l10n.libraryFilterDuration,
                    active: state.filters.durationBucket != null,
                    onTap: () => _showDurationSheet(context, cubit, l10n),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: l10n.libraryFilterSeries,
                    active: state.filters.seriesId != null,
                    onTap: () => _showSeriesSheet(context, cubit, state, l10n),
                  ),
                ],
              ),
            ),
          ),
          if (!state.filters.isEmpty)
            TextButton(
              onPressed: cubit.clearFilters,
              child: Text(l10n.libraryClearFilters),
            ),
        ],
      ),
    );
  }

  void _showLanguageSheet(BuildContext context, LibraryCubit cubit, AppLocalizations l10n) {
    _showOptionsSheet<StoryLanguage?>(
      context: context,
      options: {
        null: l10n.libraryClearFilters,
        StoryLanguage.egyptianArabic: l10n.languageEgyptian,
        StoryLanguage.msaSimplified: l10n.languageMsa,
      },
      onSelected: cubit.setLanguageFilter,
    );
  }

  void _showAgeSheet(BuildContext context, LibraryCubit cubit, AppLocalizations l10n) {
    _showOptionsSheet<AgeBand?>(
      context: context,
      options: {
        null: l10n.libraryClearFilters,
        AgeBand.age4to5: l10n.ageBand4to5,
        AgeBand.age6to7: l10n.ageBand6to7,
        AgeBand.age8plus: l10n.ageBand8plus,
      },
      onSelected: cubit.setAgeFilter,
    );
  }

  void _showDurationSheet(BuildContext context, LibraryCubit cubit, AppLocalizations l10n) {
    _showOptionsSheet<DurationBucket?>(
      context: context,
      options: {
        null: l10n.libraryClearFilters,
        DurationBucket.short: '٣-٥ د',
        DurationBucket.standard: '٦-٨ د',
        DurationBucket.long: '٩-١٢ د',
      },
      onSelected: cubit.setDurationFilter,
    );
  }

  void _showSeriesSheet(
    BuildContext context,
    LibraryCubit cubit,
    LibraryLoaded state,
    AppLocalizations l10n,
  ) {
    _showOptionsSheet<String?>(
      context: context,
      options: {
        null: l10n.libraryClearFilters,
        for (final s in state.allSeries) s.id: s.title,
      },
      onSelected: cubit.setSeriesFilter,
    );
  }

  void _showOptionsSheet<T>({
    required BuildContext context,
    required Map<T, String> options,
    required void Function(T) onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final entry in options.entries)
                ListTile(
                  title: Text(entry.value),
                  onTap: () {
                    onSelected(entry.key);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => onTap(),
    );
  }
}
