import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _quoteChannelId = 'daily_quote';
  static const _checkInChannelId = 'checkin_reminders';

  static const List<String> _dailyQuotes = [
    'Peace grows when you choose steady action over passing noise.',
    'You do not have to win the whole month today—just keep this one hour honest.',
    'Notice the urge, slow your breathing, and let it pass without obeying it.',
    'Character is shaped in the quiet choices no one else sees.',
    'Guard your attention closely; what you dwell on shapes who you become.',
    'A calm setback reviewed honestly teaches more than a day of pretending.',
    'Rest with gratitude tonight, then step back onto the path tomorrow.',
  ];

  Future<void> init() async {
    if (kIsWeb || _initialized) return;

    tz.initializeTimeZones();
    try {
      final zoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zoneName.toString()));
    } catch (e) {
      debugPrint('Timezone lookup fallback to UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> syncSchedules({
    required bool enabled,
    required TimeOfDay morningReminder,
    required TimeOfDay nightReminder,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    await _plugin.cancelAll();
    if (!enabled) return;

    // 1. Rotating daily quote on lock screen (IDs 101..107, Mon..Sun)
    final quoteTime = morningReminder;
    for (int weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      final quote = _dailyQuotes[weekday - 1];
      await _scheduleWeekly(
        id: 100 + weekday,
        weekday: weekday,
        time: quoteTime,
        title: 'SteadFast · Daily Reflection',
        body: quote,
        channelId: _quoteChannelId,
        channelName: 'Daily Lock-Screen Quotes',
        channelDescription: 'Daily reflection displayed on your lock screen.',
        useBigText: true,
      );
    }

    // 2. Multiple daily check-in reminders (distinct IDs so none overwrite)
    await _scheduleDaily(
      id: 201,
      time: morningReminder,
      title: 'Morning Check-In',
      body: 'Take 30 seconds to set your intention for the day.',
    );

    final morningFollowUp = _addMinutes(morningReminder, 120);
    await _scheduleDaily(
      id: 202,
      time: morningFollowUp,
      title: 'Still Time to Check In',
      body: 'Keep your streak steady—log your morning check-in.',
    );

    await _scheduleDaily(
      id: 203,
      time: const TimeOfDay(hour: 13, minute: 0),
      title: 'Midday Reset',
      body: 'Pause for a calm breath or read a page in your Library.',
    );

    await _scheduleDaily(
      id: 204,
      time: nightReminder,
      title: 'Night Check-In Is Open',
      body: 'Close out today with an honest reflection.',
    );

    final nightFollowUp = _addMinutes(nightReminder, 45, capAtMidnight: true);
    await _scheduleDaily(
      id: 205,
      time: nightFollowUp,
      title: 'Final Reminder Tonight',
      body: 'Wrap up your night check-in before you sleep.',
    );
  }

  /// Optional: call after a user completes morning/night check-in to skip
  /// just the follow-up ping if needed later.
  Future<void> cancelFollowUp(int id) async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(id: id);
  }

  Future<void> _scheduleDaily({
    required int id,
    required TimeOfDay time,
    required String title,
    required String body,
  }) async {
    final details = _buildDetails(
      channelId: _checkInChannelId,
      channelName: 'Check-In Reminders',
      channelDescription: 'Multiple reminders for morning and night check-ins.',
      body: body,
      useBigText: false,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(time),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeekly({
    required int id,
    required int weekday,
    required TimeOfDay time,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required bool useBigText,
  }) async {
    final details = _buildDetails(
      channelId: channelId,
      channelName: channelName,
      channelDescription: channelDescription,
      body: body,
      useBigText: useBigText,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfWeekdayAndTime(weekday, time),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  NotificationDetails _buildDetails({
    required String channelId,
    required String channelName,
    required String channelDescription,
    required String body,
    required bool useBigText,
  }) {
    final android = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
      styleInformation: useBigText ? BigTextStyleInformation(body) : null,
    );
    return NotificationDetails(android: android);
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekdayAndTime(int weekday, TimeOfDay time) {
    var scheduled = _nextInstanceOfTime(time);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  TimeOfDay _addMinutes(
    TimeOfDay base,
    int minutes, {
    bool capAtMidnight = false,
  }) {
    var total = base.hour * 60 + base.minute + minutes;
    if (capAtMidnight && total > 23 * 60 + 50) {
      total = 23 * 60 + 50;
    } else {
      total %= 24 * 60;
    }
    return TimeOfDay(hour: total ~/ 60, minute: total % 60);
  }
}
