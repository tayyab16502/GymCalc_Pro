import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../../main.dart';
import '../../../core/services/notification_service.dart';
import '../../../../models/user_profile_entity.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _waterReminders = true;
  bool _mealReminders = true;
  bool _workoutReminders = true;
  bool _weeklyReports = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
  }

  Future<void> _loadNotificationPreferences() async {
    final db = ref.read(localDbProvider);
    final profile = await db.getUserProfile();

    if (profile != null) {
      setState(() {
        _waterReminders = profile.waterReminders;
        _mealReminders = profile.mealReminders;
        _workoutReminders = profile.workoutReminders;
        _weeklyReports = profile.weeklyReports;
      });
    }
  }

  Future<void> _updatePreference(String key, bool value) async {
    setState(() {
      if (key == 'waterReminders') _waterReminders = value;
      if (key == 'mealReminders') _mealReminders = value;
      if (key == 'workoutReminders') _workoutReminders = value;
      if (key == 'weeklyReports') _weeklyReports = value;
    });

    final db = ref.read(localDbProvider);
    final profile = await db.getUserProfile();

    if (profile != null) {
      if (key == 'waterReminders') profile.waterReminders = value;
      if (key == 'mealReminders') profile.mealReminders = value;
      if (key == 'workoutReminders') profile.workoutReminders = value;
      if (key == 'weeklyReports') profile.weeklyReports = value;

      await db.saveUserProfile(profile);

      final notifService = ref.read(notificationServiceProvider);

      if (!value && key == 'waterReminders') {
        await AwesomeNotifications().cancelSchedulesByChannelKey('scheduled_channel');
      }

      await notifService.reloadAllSchedules(profile.gymTime, profile.gymDays);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.text),
          onPressed: () => context.pop(),
        ),
        title: Text('Settings', style: TextStyle(color: context.text, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPremiumCard(),
            const SizedBox(height: 32),
            _buildSectionTitle('Profile & Units'),
            _buildSettingsGroup(
              children: [
                _buildListTile(Icons.person_outline_rounded, 'Personal Details', 'Name, Weight, Height & Goals', onTap: () => context.push('/edit-profile')),
                _buildListTile(Icons.dark_mode_rounded, 'App Theme', 'Current: $currentTheme', onTap: () => _showThemeDialog(currentTheme), isLast: true),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Smart Reminders (Local Sync)'),
            _buildSettingsGroup(
              children: [
                _buildSwitchTile(Icons.water_drop_rounded, 'Water Reminders', _waterReminders, (val) => _updatePreference('waterReminders', val)),
                _buildSwitchTile(Icons.restaurant_rounded, 'Meal Reminders', _mealReminders, (val) => _updatePreference('mealReminders', val)),
                _buildSwitchTile(Icons.fitness_center_rounded, 'Workout Reminders', _workoutReminders, (val) => _updatePreference('workoutReminders', val)),
                _buildSwitchTile(Icons.insights_rounded, 'Weekly Progress', _weeklyReports, (val) => _updatePreference('weeklyReports', val), isLast: true),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Account Security'),
            _buildSettingsGroup(
              children: [
                _buildListTile(Icons.delete_forever_rounded, 'Delete Account', 'Permanently remove all data',
                    onTap: _showDeleteAccountDialog, isLast: true, iconColor: Colors.redAccent),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [context.primary, context.primary.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.star_rounded, color: context.white, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GymCalc Premium', style: TextStyle(color: context.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Advanced analytics & insights', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(title, style: TextStyle(color: context.textSecondary, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildSettingsGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.bg, width: 1),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildListTile(IconData icon, String title, String subtitle, {required VoidCallback onTap, bool isLast = false, Color? iconColor}) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: iconColor ?? context.primary, size: 22),
          title: Text(title, style: TextStyle(color: context.text, fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: TextStyle(color: context.textSecondary, fontSize: 12)),
          trailing: Icon(Icons.arrow_forward_ios_rounded, color: context.textSecondary, size: 12),
        ),
        if (!isLast) Divider(color: context.bg, thickness: 1, height: 1),
      ],
    );
  }

  Widget _buildSwitchTile(IconData icon, String title, bool value, Function(bool) onChanged, {bool isLast = false}) {
    return Column(
      children: [
        SwitchListTile(
          value: value,
          onChanged: onChanged,
          secondary: Icon(icon, color: context.primary, size: 22),
          title: Text(title, style: TextStyle(color: context.text, fontSize: 14, fontWeight: FontWeight.w600)),
          activeColor: context.primary,
        ),
        if (!isLast) Divider(color: context.bg, thickness: 1, height: 1),
      ],
    );
  }

  void _showThemeDialog(String currentTheme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('App Theme', style: TextStyle(color: context.text, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Light', 'Dark', 'AMOLED'].map((t) => RadioListTile(
            title: Text(t, style: TextStyle(color: context.text)),
            value: t, groupValue: currentTheme, activeColor: context.primary,
            onChanged: (val) {
              ref.read(themeProvider.notifier).setTheme(val.toString());
              Navigator.pop(context);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.surface,
        title: Text('Delete Account?', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        content: Text('This will permanently erase all your data from our servers.', style: TextStyle(color: context.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: _handleDeleteAccount,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      await user.delete();
      context.go('/login');
    }
  }
}