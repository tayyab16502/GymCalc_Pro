import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'routes/app_router.dart';
import 'core/database/local_db_service.dart';
import 'core/services/sync_service.dart';
import 'core/services/notification_service.dart';

final localDbProvider = Provider<LocalDbService>((ref) {
  return LocalDbService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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

  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('theme') ?? 'Dark';

  runApp(
    ProviderScope(
      overrides: [
        initialThemeProvider.overrideWithValue(savedTheme),
      ],
      child: const GymCalcProApp(),
    ),
  );
}

class GymCalcProApp extends ConsumerWidget {
  const GymCalcProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start Firestore Sync
    ref.watch(firestoreProfileSyncProvider);

    // Initialize Notification Listeners and Schedules
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifService = ref.read(notificationServiceProvider);
      await notifService.init();

      final db = ref.read(localDbProvider);
      final profile = await db.getUserProfile();

      if (profile != null) {
        // Load all schedules (Gym, Meals, Water) on app start
        await notifService.reloadAllSchedules(
          profile.gymTime,
          profile.gymDays,
        );
      }
    });

    final currentTheme = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'GymCalc Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(currentTheme),
      routerConfig: appRouter,
    );
  }
}