import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/app_notification_entity.dart';
import '../../../main.dart';
import '../../../models/user_profile_entity.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});

class NotificationService {
  final Ref ref;

  NotificationService(this.ref);

  Future<void> init() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'basic_channel',
          channelName: 'Basic Notifications',
          channelDescription: 'Notification channel for general alerts',
          defaultColor: const Color(0xFFE94560),
          ledColor: Colors.white,
          importance: NotificationImportance.High,
          channelShowBadge: true,
        ),
        NotificationChannel(
          channelKey: 'scheduled_channel',
          channelName: 'Scheduled Notifications',
          channelDescription: 'Notification channel for reminders',
          defaultColor: const Color(0xFFE94560),
          ledColor: Colors.white,
          importance: NotificationImportance.High,
          locked: false,
        ),
      ],
      debug: true,
    );

    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
      onNotificationCreatedMethod: _onNotificationCreatedMethod,
      onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
    );
  }

  @pragma("vm:entry-point")
  static Future<void> _onActionReceivedMethod(ReceivedAction receivedAction) async {}

  @pragma("vm:entry-point")
  static Future<void> _onNotificationCreatedMethod(ReceivedNotification receivedNotification) async {}

  @pragma("vm:entry-point")
  static Future<void> _onNotificationDisplayedMethod(ReceivedNotification receivedNotification) async {}

  @pragma("vm:entry-point")
  static Future<void> _onDismissActionReceivedMethod(ReceivedAction receivedAction) async {}

  Future<void> _saveToDatabase(String title, String body, IconData icon, Color color) async {
    final db = ref.read(localDbProvider);
    final notif = AppNotificationEntity()
      ..title = title
      ..description = body
      ..date = DateTime.now()
      ..iconCode = icon.codePoint
      ..colorValue = color.value
      ..isRead = false;
    await db.saveNotification(notif);
  }

  Future<void> triggerAndSaveNotification({
    required int id,
    required String title,
    required String body,
    required IconData icon,
    required Color color,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'basic_channel',
        title: title,
        body: body,
        category: NotificationCategory.Message,
      ),
    );
    await _saveToDatabase(title, body, icon, color);
  }

  Future<void> _saveAuthNotification() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    String? lastSyncDate = prefs.getString('last_sync_notification_date');

    if (lastSyncDate != today) {
      await _saveToDatabase(
        'Account Synced 🛡️',
        'Your workout and diet data is securely backed up to the cloud.',
        Icons.sync_lock_rounded,
        Colors.blue,
      );
      await prefs.setString('last_sync_notification_date', today);
    }
  }

  Future<void> _checkAndTriggerProfileReminder() async {
    final db = ref.read(localDbProvider);
    UserProfileEntity? profile = await db.getUserProfile();

    if (profile != null) {
      bool isComplete = profile.age != 0 &&
          profile.weightKg != 0 &&
          profile.heightCm != 0 &&
          profile.gender.isNotEmpty &&
          profile.gender != "Not Set";

      if (!isComplete) {
        await triggerAndSaveNotification(
          id: 999,
          title: 'Complete Your Profile 📋',
          body: 'Please set your age, weight, and gender to get accurate results!',
          icon: Icons.edit_note_rounded,
          color: Colors.orange,
        );
      }
    }
  }

  Future<void> scheduleWaterReminders(bool isEnabled) async {
    await AwesomeNotifications().cancelSchedulesByChannelKey('scheduled_channel');

    if (!isEnabled) return;

    int startHour = 7;
    int startMinute = 0;

    for (int i = 0; i < 12; i++) {
      int scheduledHour = startHour + ((startMinute + (i * 75)) ~/ 60);
      int scheduledMinute = (startMinute + (i * 75)) % 60;

      if (scheduledHour > 22) break;

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 100 + i,
          channelKey: 'scheduled_channel',
          title: 'Hydration Time! 💧',
          body: 'Drink a glass of water (250ml) to stay hydrated.',
          category: NotificationCategory.Message,
        ),
        schedule: NotificationCalendar(
          hour: scheduledHour,
          minute: scheduledMinute,
          second: 0,
          millisecond: 0,
          repeats: true,
        ),
      );
    }
  }

  Future<void> scheduleGymReminders(String gymTime, List<String> gymDays, bool isEnabled) async {
    for (int i = 200; i <= 207; i++) {
      await AwesomeNotifications().cancel(i);
    }

    if (!isEnabled || gymDays.isEmpty || gymTime.isEmpty) return;

    List<String> timeParts = gymTime.split(':');
    if (timeParts.length != 2) return;
    int hour = int.parse(timeParts[0]);
    int minute = int.parse(timeParts[1]);

    Map<String, int> dayMap = {
      'Mon': 1, 'Tue': 2, 'Wed': 3, 'Thu': 4, 'Fri': 5, 'Sat': 6, 'Sun': 7,
      'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4, 'Friday': 5, 'Saturday': 6, 'Sunday': 7
    };

    for (int i = 0; i < gymDays.length; i++) {
      int? weekDay = dayMap[gymDays[i]];
      if (weekDay != null) {
        DateTime gymDateTime = DateTime(2020, 1, 1, hour, minute);
        DateTime preAlarmTime = gymDateTime.subtract(const Duration(minutes: 30));

        await AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: 200 + i,
            channelKey: 'scheduled_channel',
            title: 'Time to crush it! 🏋️‍♂️',
            body: 'Your gym session starts in 30 minutes. Get ready!',
            category: NotificationCategory.Message,
          ),
          schedule: NotificationCalendar(
            weekday: weekDay,
            hour: preAlarmTime.hour,
            minute: preAlarmTime.minute,
            second: 0,
            repeats: true,
          ),
        );
      }
    }
  }

  Future<void> scheduleMealReminders(bool isEnabled) async {
    await AwesomeNotifications().cancel(300);
    await AwesomeNotifications().cancel(301);
    await AwesomeNotifications().cancel(302);

    if (!isEnabled) return;

    await _createDailyReminder(300, 8, 30, 'Breakfast Time 🍳', 'Fuel up your morning with a healthy breakfast!');
    await _createDailyReminder(301, 13, 30, 'Lunch Time 🥗', 'Time to eat! Keep your macros in check.');
    await _createDailyReminder(302, 20, 0, 'Dinner Time 🍗', 'Last main meal of the day. End it strong!');
  }

  Future<void> _createDailyReminder(int id, int hour, int minute, String title, String body) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'scheduled_channel',
        title: title,
        body: body,
        category: NotificationCategory.Message,
      ),
      schedule: NotificationCalendar(
        hour: hour,
        minute: minute,
        second: 0,
        repeats: true,
      ),
    );
  }

  Future<void> reloadAllSchedules(String gymTime, List<String> gymDays) async {
    final db = ref.read(localDbProvider);
    final profile = await db.getUserProfile();

    bool waterOn = true;
    bool mealOn = true;
    bool gymOn = true;

    if (profile != null) {
      waterOn = profile.waterReminders;
      mealOn = profile.mealReminders;
      gymOn = profile.workoutReminders;
    }

    await scheduleWaterReminders(waterOn);
    await scheduleMealReminders(mealOn);
    await scheduleGymReminders(gymTime, gymDays, gymOn);
    await _checkAndTriggerProfileReminder();
    await _saveAuthNotification();
  }
}