import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine_reminder.dart';
import '../theme/shabbas_colors.dart';

/// Schedules the daily "take your medicine" alarm notification for each
/// [MedicineReminder], using the Shabbas-brand small icon and navy colour
/// (Shabbas-Brand-Kit/05-app-bar). Not supported on web, where it no-ops.
class MedicineAlarmScheduler {
  MedicineAlarmScheduler._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _channelId = 'medicine_reminders';
  static const _channelName = 'Medicine reminders';

  /// Sets up the plugin and timezone data, and requests the Android 13+
  /// notification permission. Safe to call repeatedly; swallows failures
  /// (e.g. no platform implementation registered, as in widget tests)
  /// since a reminder that can't notify shouldn't crash the save flow.
  static Future<void> init() async {
    if (kIsWeb || _ready) return;

    try {
      tz_data.initializeTimeZones();
      try {
        final name = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(name.identifier));
      } catch (_) {
        // Fall back to the default (UTC) location if the device zone can't
        // be resolved; the alarm still fires at the right instant, just
        // without daylight-saving awareness.
      }

      const androidInit = AndroidInitializationSettings('ic_stat_shabbas');
      const darwinInit = DarwinInitializationSettings();
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidInit, iOS: darwinInit),
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _ready = true;
    } catch (e) {
      debugPrint('MedicineAlarmScheduler.init failed: $e');
    }
  }

  static Future<void> schedule(MedicineReminder reminder) async {
    if (kIsWeb) return;
    await init();
    if (!_ready) return;

    try {
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: 'शाब्बास',
        body: 'Time to take ${reminder.name}',
        scheduledDate: _nextInstanceOf(reminder.time),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: 'Daily medicine reminder alarms',
            icon: 'ic_stat_shabbas',
            color: ShabbasColors.navy,
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('MedicineAlarmScheduler.schedule failed: $e');
    }
  }

  static Future<void> cancel(int id) async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('MedicineAlarmScheduler.cancel failed: $e');
    }
  }

  static tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
