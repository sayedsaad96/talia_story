import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'localization/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import '../content/repositories/content_repository.dart';
import '../user/repositories/user_state_repository.dart';

class TaliaStoryApp extends StatefulWidget {
  const TaliaStoryApp({
    super.key,
    required this.contentRepository,
    required this.userStateRepository,
  });

  final ContentRepository contentRepository;
  final UserStateRepository userStateRepository;

  @override
  State<TaliaStoryApp> createState() => _TaliaStoryAppState();
}

class _TaliaStoryAppState extends State<TaliaStoryApp> {
  late final router = buildAppRouter(widget.userStateRepository);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ContentRepository>.value(value: widget.contentRepository),
        RepositoryProvider<UserStateRepository>.value(value: widget.userStateRepository),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.night(),
        themeMode: ThemeMode.light,
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    );
  }
}
