import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/progress/data/app_state_controller.dart';
import '../../../l10n/generated/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  String _level = 'Grand débutant';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final pages = [
      (
        icon: Icons.school_rounded,
        title: strings.welcomeTitle,
        text: strings.welcomeDescription,
      ),
      (
        icon: Icons.route_rounded,
        title: strings.progressivePath,
        text: strings.progressivePathDescription,
      ),
      (
        icon: Icons.terminal_rounded,
        title: strings.practiceTitle,
        text: strings.practiceDescription,
      ),
      (
        icon: Icons.tune_rounded,
        title: strings.startingPoint,
        text: strings.startingPointDescription,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: () => _controller.animateToPage(
                    3,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOut,
                  ),
                  child: Text(strings.skip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (context, index) {
                  final item = pages[index];
                  return Semantics(
                    label: 'Étape ${index + 1} sur ${pages.length}',
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 132,
                                height: 132,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFDD0031),
                                      Color(0xFF6A1B9A),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(38),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: Colors.white,
                                  size: 66,
                                ),
                              ),
                              const SizedBox(height: 36),
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 14),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 520,
                                ),
                                child: Text(
                                  item.text,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              if (index == 3) ...[
                                const SizedBox(height: 28),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 420,
                                  ),
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _level,
                                    decoration: const InputDecoration(
                                      labelText: 'Niveau initial',
                                    ),
                                    items:
                                        const [
                                              'Grand débutant',
                                              'Notions de JavaScript',
                                              'Notions de TypeScript',
                                              'Déjà utilisé Angular',
                                            ]
                                            .map(
                                              (level) => DropdownMenuItem(
                                                value: level,
                                                child: Text(level),
                                              ),
                                            )
                                            .toList(),
                                    onChanged: (value) => setState(
                                      () => _level = value ?? _level,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  width: index == _page ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == _page
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: 420,
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    if (_page < 3) {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    } else {
                      ref
                          .read(appStateProvider.notifier)
                          .completeOnboarding(_level);
                    }
                  },
                  child: Text(
                    _page == 3
                        ? strings.startLearning
                        : strings.continueOnboarding,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
