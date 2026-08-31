import 'package:go_router/go_router.dart';

import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/parent_settings/presentation/parent_settings_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/series/presentation/series_details_screen.dart';
import '../../features/story_complete/presentation/story_complete_screen.dart';
import '../../features/story_details/presentation/story_details_screen.dart';
import '../../user/repositories/user_state_repository.dart';
import 'app_shell.dart';

/// `03_PRD.md` §7 information architecture, implemented with a bottom-nav
/// shell for Home/Explore/Favorites/Parent and modal-style push routes for
/// series, story details, reader, and story-complete.
GoRouter buildAppRouter(UserStateRepository userStateRepository) {
  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final onboardingComplete = userStateRepository.getPreferences().onboardingComplete;
      final goingToOnboarding = state.matchedLocation == '/onboarding';
      if (!onboardingComplete && !goingToOnboarding) return '/onboarding';
      if (onboardingComplete && goingToOnboarding) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (context, state) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/library', builder: (context, state) => const LibraryScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/favorites', builder: (context, state) => const FavoritesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const ParentSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/series/:id',
        builder: (context, state) =>
            SeriesDetailsScreen(seriesId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/story/:id',
        builder: (context, state) =>
            StoryDetailsScreen(storyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/reader/:id',
        builder: (context, state) => ReaderScreen(storyId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/story-complete/:id',
        builder: (context, state) =>
            StoryCompleteScreen(storyId: state.pathParameters['id']!),
      ),
    ],
  );
}
