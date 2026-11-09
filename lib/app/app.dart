import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/notification_service.dart';
import '../features/progress/data/app_state_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class AngularAcademyApp extends ConsumerWidget {
  const AngularAcademyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      appStateProvider.select(
        (state) => (state.themeMode, state.textScale, state.localeCode),
      ),
    );
    final router = ref.watch(appRouterProvider);
    ref.listen(
      notificationRouteProvider,
      (_, next) => next.whenData(router.go),
    );
    return MaterialApp.router(
      title: 'Angular Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.$1,
      locale: Locale(settings.$3),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(settings.$2)),
          child: child!,
        );
      },
      routerConfig: router,
    );
  }
}
