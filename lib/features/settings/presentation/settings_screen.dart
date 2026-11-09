import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_info.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/widgets/content_layout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../progress/data/app_state_controller.dart';
import '../../progress/domain/app_state.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final settings = ref.watch(appStateProvider);
    final controller = ref.read(appStateProvider.notifier);
    final notifications = ref.read(notificationServiceProvider);
    return ContentLayout(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            strings.settings,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 22),
          _SettingsSection(
            title: strings.appearance,
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(strings.theme),
                subtitle: const Text('Clair, sombre ou réglage du système'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(strings.light),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto_outlined),
                      label: Text(strings.automatic),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(strings.dark),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (selection) =>
                      controller.setThemeMode(selection.first),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.text_fields),
                title: const Text('Taille du texte'),
                subtitle: Text('${(settings.textScale * 100).round()} %'),
              ),
              Slider(
                value: settings.textScale,
                min: .85,
                max: 1.35,
                divisions: 10,
                label: '${(settings.textScale * 100).round()} %',
                onChanged: controller.setTextScale,
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(strings.language),
                trailing: DropdownButton<String>(
                  value: settings.localeCode,
                  items: const [
                    DropdownMenuItem(value: 'fr', child: Text('Français')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (value) {
                    if (value != null) controller.setLocale(value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: strings.learning,
            children: [
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Objectif quotidien'),
                subtitle: Text('${settings.dailyGoalMinutes} minutes par jour'),
              ),
              Slider(
                value: settings.dailyGoalMinutes.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '${settings.dailyGoalMinutes} min',
                onChanged: (value) => controller.setDailyGoal(value.round()),
              ),
              SwitchListTile(
                value: settings.animationsEnabled,
                onChanged: (value) =>
                    controller.setAnimationsEnabled(enabled: value),
                secondary: const Icon(Icons.animation),
                title: const Text('Animations discrètes'),
                subtitle: const Text('Transitions et célébrations visuelles'),
              ),
              SwitchListTile(
                value: settings.soundsEnabled,
                onChanged: (value) =>
                    controller.setSoundsEnabled(enabled: value),
                secondary: const Icon(Icons.volume_up_outlined),
                title: const Text('Sons de réussite'),
                subtitle: const Text('Préférence appliquée aux célébrations'),
              ),
              SwitchListTile(
                value: settings.reminderEnabled,
                onChanged: (value) => _toggleReminder(
                  context,
                  controller,
                  notifications,
                  enabled: value,
                  hour: settings.reminderHour,
                  minute: settings.reminderMinute,
                  days: settings.reminderDays,
                ),
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(strings.dailyReminder),
                subtitle: Text(
                  notifications.canSchedule
                      ? strings.dailyReminderDescription
                      : 'Les rappels planifiés nécessitent Android',
                ),
              ),
              if (settings.reminderEnabled) ...[
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Heure du rappel'),
                  trailing: Text(
                    '${settings.reminderHour.toString().padLeft(2, '0')}:'
                    '${settings.reminderMinute.toString().padLeft(2, '0')}',
                  ),
                  onTap: () async {
                    final selected = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: settings.reminderHour,
                        minute: settings.reminderMinute,
                      ),
                    );
                    if (selected == null) return;
                    final scheduled = await notifications.scheduleWeekly(
                      hour: selected.hour,
                      minute: selected.minute,
                      weekdays: settings.reminderDays,
                    );
                    controller.setReminder(
                      enabled: scheduled,
                      hour: selected.hour,
                      minute: selected.minute,
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Wrap(
                    spacing: 6,
                    children:
                        const [
                          (1, 'L'),
                          (2, 'M'),
                          (3, 'M'),
                          (4, 'J'),
                          (5, 'V'),
                          (6, 'S'),
                          (7, 'D'),
                        ].map((day) {
                          final selected = settings.reminderDays.contains(
                            day.$1,
                          );
                          return FilterChip(
                            label: Text(day.$2),
                            selected: selected,
                            onSelected: (value) async {
                              final days = {...settings.reminderDays};
                              value ? days.add(day.$1) : days.remove(day.$1);
                              if (days.isEmpty) return;
                              final scheduled = await notifications
                                  .scheduleWeekly(
                                    hour: settings.reminderHour,
                                    minute: settings.reminderMinute,
                                    weekdays: days,
                                  );
                              controller.setReminder(
                                enabled: scheduled,
                                days: days,
                              );
                            },
                          );
                        }).toList(),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.notification_add_outlined),
                  title: const Text('Tester la notification'),
                  onTap: () async {
                    final shown = await notifications.showTest();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          shown
                              ? 'Notification de test envoyée'
                              : 'Autorisation de notification refusée',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: 'Données',
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: Text(strings.exportProgress),
                subtitle: const Text('Copier un document JSON'),
                onTap: () async {
                  final encoded = const JsonEncoder.withIndent(
                    '  ',
                  ).convert(settings.toJson());
                  await Clipboard.setData(ClipboardData(text: encoded));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progression copiée au format JSON'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: Text(strings.importProgress),
                subtitle: const Text('Coller un document JSON valide'),
                onTap: () => _showImportDialog(context, controller),
              ),
              ListTile(
                leading: Icon(
                  Icons.restart_alt,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  'Réinitialiser et relancer l’onboarding',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () => _confirmReset(context, controller),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsSection(
            title: strings.about,
            children: const [
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Angular Academy'),
                subtitle: Text(
                  'Version $appVersion · Cours hors connexion en français',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _toggleReminder(
    BuildContext context,
    AppStateController controller,
    NotificationService notifications, {
    required bool enabled,
    required int hour,
    required int minute,
    required Set<int> days,
  }) async {
    if (!enabled) {
      await notifications.cancelReminders();
      controller.setReminder(enabled: false);
      return;
    }
    if (!notifications.canSchedule) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La planification automatique est disponible sur Android. '
            'Une notification de test reste possible sur cette plateforme.',
          ),
        ),
      );
      return;
    }
    final granted = await notifications.requestPermission();
    if (!granted) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Autorisation de notification refusée')),
      );
      return;
    }
    final scheduled = await notifications.scheduleWeekly(
      hour: hour,
      minute: minute,
      weekdays: days,
    );
    controller.setReminder(enabled: scheduled);
  }

  Future<void> _showImportDialog(
    BuildContext context,
    AppStateController controller,
  ) async {
    final textController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Importer une progression'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: textController,
            minLines: 7,
            maxLines: 14,
            decoration: const InputDecoration(
              hintText: 'Collez le JSON exporté ici',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remplacer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      textController.dispose();
      return;
    }
    try {
      final value = jsonDecode(textController.text);
      if (value is! Map<String, dynamic>) {
        throw const FormatException('La racine doit être un objet.');
      }
      const requiredKeys = [
        'onboardingComplete',
        'completedLessonIds',
        'totalXp',
        'quizScores',
        'favoriteIds',
      ];
      if (!requiredKeys.every(value.containsKey)) {
        throw const FormatException('Le document est incomplet.');
      }
      AppState.fromJson(value);
      await controller.importState(value);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Progression importée')));
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Import impossible : le document JSON est invalide ou incomplet.',
          ),
        ),
      );
    } finally {
      textController.dispose();
    }
  }

  Future<void> _confirmReset(
    BuildContext context,
    AppStateController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tout réinitialiser ?'),
        content: const Text(
          'La progression, les favoris et les scores seront supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.reset();
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }
}
