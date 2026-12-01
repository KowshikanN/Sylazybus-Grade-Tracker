import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'database_service.dart';

// Schedules a reminder 24 hours before each assessment is due.
// Always rebuilt from the DB, so the DB stays the single source of truth.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // How a reminder looks on Android / iOS
  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'assessment_reminders', // channel id
      'Assessment reminders', // channel name (shown in phone settings)
      channelDescription: 'Reminds you 24 hours before an assessment is due',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  // Call once when the app starts
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(), // asks iOS permission on init
    );
    await _plugin.initialize(settings: settings);

    // Android 13+ needs the user to allow notifications
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  // Cancels everything, then schedules one reminder per upcoming assessment.
  // Call after any change to courses/assessments.
  Future<void> syncNotifications() async {
    try {
      await init();
      await _plugin.cancelAll();

      final assessments = await DatabaseService.instance.getAllAssessments();
      final now = DateTime.now();

      for (final a in assessments) {
        // Skip: no id, no due date, or already graded (nothing to remind)
        if (a.id == null || a.dueDate == null || a.grade != null) continue;

        // Calendar treats due time as 11:59 PM on the due date
        final due = DateTime(
          a.dueDate!.year,
          a.dueDate!.month,
          a.dueDate!.day,
          23,
          59,
        );

        //------------------------------tweak to test-----------------------------------
        final remindAt = due.subtract(
          const Duration(hours: 24),
        ); // Original, comment out for production
        // final remindAt = DateTime.now().add(const Duration(minutes: 1)); // TEST ONLY, uncomment for testing

        if (remindAt.isBefore(now)) continue; // reminder time already passed

        await _plugin.zonedSchedule(
          id: a.id!, // assessment's DB id = notification id
          title: '${a.code} ${a.name} is due in 24 hours',
          body: 'Due tomorrow at 11:59 PM',
          // Absolute moment in time, so the device time zone doesn't matter
          scheduledDate: tz.TZDateTime.from(remindAt, tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      // A notification problem should never crash the app
      debugPrint('syncNotifications failed: $e');
    }
  }

  // TESTING ONLY: fires a reminder in [seconds] seconds
  Future<void> testReminder({int seconds = 10}) async {
    await init();
    await _plugin.zonedSchedule(
      id: 999999,
      title: 'Test reminder',
      body: 'Notifications are working',
      scheduledDate: tz.TZDateTime.now(tz.UTC).add(Duration(seconds: seconds)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
