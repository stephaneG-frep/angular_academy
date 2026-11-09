import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => const UnsupportedNotificationService(),
);

/// Routes à ouvrir suite au toucher d'une notification.
final notificationRouteProvider = StreamProvider<String>(
  (ref) => ref.watch(notificationServiceProvider).selectedRoutes,
);

abstract interface class NotificationService {
  bool get canSchedule;

  /// Route portée par une notification touchée, y compris celle qui a lancé
  /// l'application.
  Stream<String> get selectedRoutes;

  Future<bool> requestPermission();

  Future<bool> scheduleWeekly({
    required int hour,
    required int minute,
    required Set<int> weekdays,
  });

  Future<void> cancelReminders();

  Future<bool> showTest();
}

class UnsupportedNotificationService implements NotificationService {
  const UnsupportedNotificationService();

  @override
  bool get canSchedule => false;

  @override
  Stream<String> get selectedRoutes => const Stream.empty();

  @override
  Future<void> cancelReminders() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> scheduleWeekly({
    required int hour,
    required int minute,
    required Set<int> weekdays,
  }) async => false;

  @override
  Future<bool> showTest() async => false;
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService._(this._plugin, this._taps, this._launchRoute);

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _taps;
  String? _launchRoute;

  static Future<LocalNotificationService> initialize() async {
    final plugin = FlutterLocalNotificationsPlugin();
    final taps = StreamController<String>.broadcast();
    tz.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } on Object {
      // The timezone package keeps UTC as a safe fallback.
    }
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_academy'),
        linux: LinuxInitializationSettings(
          defaultActionName: 'Ouvrir Angular Academy',
        ),
        web: WebInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        final route = _routeFrom(response.payload);
        if (route != null) taps.add(route);
      },
    );
    String? launchRoute;
    try {
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        launchRoute = _routeFrom(launch!.notificationResponse?.payload);
      }
    } on Object {
      // Non pris en charge sur certaines plateformes : pas de route initiale.
    }
    return LocalNotificationService._(plugin, taps, launchRoute);
  }

  static String? _routeFrom(String? payload) =>
      payload != null && payload.startsWith('/') ? payload : null;

  @override
  Stream<String> get selectedRoutes async* {
    final launch = _launchRoute;
    _launchRoute = null;
    if (launch != null) yield launch;
    yield* _taps.stream;
  }

  @override
  bool get canSchedule =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                WebFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return true;
  }

  @override
  Future<bool> scheduleWeekly({
    required int hour,
    required int minute,
    required Set<int> weekdays,
  }) async {
    if (!canSchedule || weekdays.isEmpty) return false;
    await cancelReminders();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'learning_reminders',
        'Rappels d’apprentissage',
        channelDescription:
            'Rappels choisis pour reprendre le parcours Angular',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    for (final weekday in weekdays) {
      await _plugin.zonedSchedule(
        id: 700 + weekday,
        title: 'Votre session Angular vous attend',
        body: 'Quelques minutes aujourd’hui suffisent pour garder votre série.',
        scheduledDate: _nextWeekday(weekday, hour, minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: '/dashboard',
      );
    }
    return true;
  }

  @override
  Future<void> cancelReminders() async {
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(id: 700 + weekday);
    }
  }

  @override
  Future<bool> showTest() async {
    final granted = await requestPermission();
    if (!granted) return false;
    await _plugin.show(
      id: 799,
      title: 'Angular Academy',
      body: 'Les rappels fonctionnent. À bientôt pour une nouvelle leçon !',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'learning_reminders',
          'Rappels d’apprentissage',
          channelDescription:
              'Rappels choisis pour reprendre le parcours Angular',
          importance: Importance.high,
          priority: Priority.high,
        ),
        linux: LinuxNotificationDetails(),
        web: WebNotificationDetails(),
      ),
      payload: '/dashboard',
    );
    return true;
  }

  tz.TZDateTime _nextWeekday(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
