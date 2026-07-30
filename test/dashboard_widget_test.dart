import 'package:angular_academy/features/dashboard/presentation/dashboard_screen.dart';
import 'package:angular_academy/features/progress/data/local_store.dart';
import 'package:angular_academy/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('le tableau de bord affiche les indicateurs principaux', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(MemoryLocalStore())],
        child: const MaterialApp(
          locale: Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prêt à progresser ?'), findsOneWidget);
    expect(find.text('CONTINUER LE PARCOURS'), findsOneWidget);
    expect(find.text('points XP'), findsOneWidget);
  });
}
