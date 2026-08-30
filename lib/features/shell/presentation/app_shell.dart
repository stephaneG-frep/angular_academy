import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/breakpoints.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../progress/data/app_state_controller.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _Destination(Icons.home_outlined, Icons.home_rounded),
    _Destination(Icons.route_outlined, Icons.route_rounded),
    _Destination(Icons.code_outlined, Icons.code_rounded),
    _Destination(Icons.rocket_launch_outlined, Icons.rocket_launch),
    _Destination(Icons.insights_outlined, Icons.insights),
    _Destination(Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(int index) {
      const locations = [
        '/dashboard',
        '/courses',
        '/exercises',
        '/projects',
        '/progress',
        '/settings',
      ];
      ref.read(appStateProvider.notifier).saveLocation(locations[index]);
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }

    final strings = AppLocalizations.of(context);
    final labels = [
      strings.home,
      strings.learningPath,
      strings.practice,
      strings.projects,
      strings.progress,
      strings.settings,
    ];
    final mobileLabels = [
      strings.home,
      strings.learningPath,
      strings.practice,
      strings.projects,
      strings.progressShort,
      strings.settingsShort,
    ];
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    // A phone in landscape can be wider than the mobile breakpoint while
    // still being too short for six NavigationRail destinations and the logo.
    final useBottomNavigation = width < Breakpoints.mobile || size.height < 600;
    if (useBottomNavigation) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: go,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: _destinations.indexed
              .map(
                (entry) => NavigationDestination(
                  icon: Icon(entry.$2.icon),
                  selectedIcon: Icon(entry.$2.selectedIcon),
                  label: mobileLabels[entry.$1],
                ),
              )
              .toList(),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            child: NavigationRail(
              extended: width >= Breakpoints.desktop,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: go,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Semantics(
                  label: 'Angular Academy',
                  child: const _Logo(),
                ),
              ),
              destinations: _destinations.indexed
                  .map(
                    (entry) => NavigationRailDestination(
                      icon: Icon(entry.$2.icon),
                      selectedIcon: Icon(entry.$2.selectedIcon),
                      label: Text(labels[entry.$1]),
                    ),
                  )
                  .toList(),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.asset(
        'assets/branding/angular_academy_icon.png',
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _Destination {
  const _Destination(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;
}
