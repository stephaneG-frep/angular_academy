import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'core/services/notification_service.dart';
import 'features/progress/data/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<dynamic>('angular_academy');
  final notificationService = await LocalNotificationService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(HiveLocalStore(box)),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const AngularAcademyApp(),
    ),
  );
}
