import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_colors.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../user/repositories/user_state_repository.dart';
import '../domain/reader_cubit.dart';
import '../domain/reader_state.dart';
import 'story_page_view.dart';

/// FR-05: page-by-page RTL reader with tap-to-reveal controls, scene progress,
/// resume, and screen-sleep prevention while actively reading (`02_MVP_SCOPE.md` §4).
class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key, required this.storyId});

  final String storyId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReaderCubit(
        contentRepository: context.read<ContentRepository>(),
        userStateRepository: context.read<UserStateRepository>(),
      )..load(storyId),
      child: _ReaderView(storyId: storyId),
    );
  }
}

class _ReaderView extends StatefulWidget {
  const _ReaderView({required this.storyId});

  final String storyId;

  @override
  State<_ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<_ReaderView> {
  PageController? _controller;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    context.read<ReaderCubit>().saveExitProgress();
    _controller?.dispose();
    super.dispose();
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.readerExitConfirmTitle),
        content: Text(l10n.readerExitConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.readerExitConfirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.readerExitConfirmOk),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit(context)) {
          if (context.mounted) context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocConsumer<ReaderCubit, ReaderState>(
          listener: (context, state) {},
          builder: (context, state) {
            if (state is ReaderLoading) return const LoadingView();
            if (state is ReaderError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<ReaderCubit>().load(widget.storyId),
              );
            }
            final loaded = state as ReaderLoaded;
            _controller ??= PageController(initialPage: loaded.pageIndex);

            return Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: loaded.story.pages.length,
                  onPageChanged: (index) => context.read<ReaderCubit>().setPage(index),
                  itemBuilder: (context, index) {
                    final page = loaded.story.pages[index];
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.read<ReaderCubit>().toggleControls(),
                      child: StoryPageContent(
                        page: page,
                        accentColor: AppColors.terracotta,
                        textScale: loaded.textScale,
                      ),
                    );
                  },
                ),
                if (loaded.controlsVisible)
                  _ReaderControls(state: loaded, storyId: widget.storyId),
                if (loaded.controlsVisible && loaded.pageIndex > 0)
                  Positioned(
                    right: 12,
                    top: MediaQuery.of(context).size.height / 2 - 24,
                    child: _NavCircleButton(
                      icon: Icons.arrow_forward_ios_rounded,
                      tooltip: 'المشهد السابق',
                      onTap: () {
                        _controller?.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  ),
                if (loaded.controlsVisible && !loaded.isLastPage)
                  Positioned(
                    left: 12,
                    top: MediaQuery.of(context).size.height / 2 - 24,
                    child: _NavCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'المشهد التالي',
                      onTap: () {
                        _controller?.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  ),
                if (loaded.controlsVisible && loaded.isLastPage)
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 28,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.terracotta,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () =>
                            context.pushReplacement('/story-complete/${loaded.story.id}'),
                        child: const Text(
                          'خلصنا الحكاية 🎉',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  const _NavCircleButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

class _ReaderControls extends StatelessWidget {
  const _ReaderControls({required this.state, required this.storyId});

  final ReaderLoaded state;
  final String storyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final totalScenes = state.story.pages.length;
    final currentScene = state.pageIndex;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 4,
            left: 12,
            right: 12,
            bottom: 10,
          ),
          color: Colors.black.withValues(alpha: 0.6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () async {
                      final view = context.findAncestorStateOfType<_ReaderViewState>();
                      final confirmed = view == null ? true : await view._confirmExit(context);
                      if (confirmed && context.mounted) context.pop();
                    },
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    tooltip: l10n.readerExit,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: _SceneProgressBar(
                        currentIndex: currentScene,
                        totalScenes: totalScenes,
                      ),
                    ),
                  ),
                  PopupMenuButton<double>(
                    icon: const Icon(Icons.text_fields_rounded, color: Colors.white),
                    onSelected: (scale) => context.read<ReaderCubit>().setTextScale(scale),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 0.9, child: Text('صغير')),
                      PopupMenuItem(value: 1.0, child: Text('عادي')),
                      PopupMenuItem(value: 1.2, child: Text('كبير')),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

class _SceneProgressBar extends StatelessWidget {
  const _SceneProgressBar({
    required this.currentIndex,
    required this.totalScenes,
  });

  final int currentIndex;
  final int totalScenes;

  @override
  Widget build(BuildContext context) {
    if (totalScenes <= 0) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: List.generate(totalScenes, (index) {
            final isActive = index == currentIndex;
            final isPassed = index < currentIndex;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                height: 4,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.goldenrod
                      : (isPassed
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.white.withValues(alpha: 0.25)),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(
          'المشهد ${currentIndex + 1} من $totalScenes',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
