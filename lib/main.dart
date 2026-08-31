import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'content/parser/content_loader.dart';
import 'content/repositories/content_repository.dart';
import 'core/storage/hive_boxes.dart';
import 'user/repositories/user_state_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveBoxes.ensureInitialized();

  final contentRepository = ContentRepository(loader: ContentLoader(rootBundle));
  final userStateRepository = UserStateRepository();

  runApp(
    TaliaStoryApp(
      contentRepository: contentRepository,
      userStateRepository: userStateRepository,
    ),
  );
}
