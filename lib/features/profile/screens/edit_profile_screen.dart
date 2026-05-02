import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/user_profile_entity.dart';
import '../../../core/services/notification_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  bool _isLoading = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _tdeeController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  String _gender = 'Male';
  String _goal = 'Maintain';
  String _activityLevel = 'Moderately Active';
  String _fitnessLevel = 'intermediate';

  int _proteinPercent = 30;
  int _carbsPercent = 40;
  int _fatsPercent = 30;

  String _gymTime = '18:00';
  List<String> _gymDays = [];

  bool _waterReminders = true;
  bool _mealReminders = true;
  bool _workoutReminders = true;
  bool _weeklyReports = true;

  final List<String> _goals = ['Lose', 'Maintain', 'Gain'];
  final List<String> _fitnessLevels = ['beginner', 'intermediate', 'advanced'];
  final List<String> _activityLevels = [
    'Sedentary',
    'Lightly Active',
    'Moderately Active',
    'Very Active',
    'Extra Active'
  ];
  final List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _tdeeController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final db = ref.read(localDbProvider);
    final profile = await db.getUserProfile();

    if (profile != null) {
      setState(() {
        _nameController.text = profile.name;
        _emailController.text = profile.email;
        _tdeeController.text = profile.tdee.toString();
        _ageController.text = profile.age.toString();
        _weightController.text = profile.weightKg.toString();
        _heightController.text = profile.heightCm.toString();

        _gender = profile.gender.isNotEmpty ? profile.gender : 'Male';
        _goal = profile.goal.isNotEmpty ? profile.goal : 'Maintain';

        _activityLevel = _activityLevels.contains(profile.activityLevel)
            ? profile.activityLevel
            : 'Moderately Active';

        _fitnessLevel = _fitnessLevels.contains(profile.fitnessLevel)
            ? profile.fitnessLevel
            : 'intermediate';

        _proteinPercent = profile.proteinPercent;
        _carbsPercent = profile.carbsPercent;
        _fatsPercent = profile.fatsPercent;
        _gymTime = profile.gymTime.isNotEmpty ? profile.gymTime : '18:00';
        _gymDays = List<String>.from(profile.gymDays);

        _waterReminders = profile.waterReminders;
        _mealReminders = profile.mealReminders;
        _workoutReminders = profile.workoutReminders;
        _weeklyReports = profile.weeklyReports;
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _isLoading = true);

    try {
      final db = ref.read(localDbProvider);
      final profile = await db.getUserProfile() ?? UserProfileEntity();

      profile.uid = user.uid;
      profile.name = _nameController.text.trim();
      profile.email = _emailController.text.trim();
      profile.tdee = int.tryParse(_tdeeController.text) ?? 2100;
      profile.age = int.tryParse(_ageController.text) ?? 25;
      profile.weightKg = double.tryParse(_weightController.text) ?? 70.0;
      profile.heightCm = double.tryParse(_heightController.text) ?? 175.0;
      profile.gender = _gender;
      profile.goal = _goal;
      profile.activityLevel = _activityLevel;
      profile.fitnessLevel = _fitnessLevel;
      profile.proteinPercent = _proteinPercent;
      profile.carbsPercent = _carbsPercent;
      profile.fatsPercent = _fatsPercent;
      profile.gymTime = _gymTime;
      profile.gymDays = _gymDays;

      profile.waterReminders = _waterReminders;
      profile.mealReminders = _mealReminders;
      profile.workoutReminders = _workoutReminders;
      profile.weeklyReports = _weeklyReports;

      await db.saveUserProfile(profile);

      final updatedData = {
        'name': _nameController.text.trim(),
        'tdee': int.tryParse(_tdeeController.text) ?? 2100,
        'age': int.tryParse(_ageController.text) ?? 25,
        'weightKg': double.tryParse(_weightController.text) ?? 70.0,
        'heightCm': double.tryParse(_heightController.text) ?? 175.0,
        'gender': _gender,
        'goal': _goal,
        'activityLevel': _activityLevel,
        'fitnessLevel': _fitnessLevel,
        'proteinPercent': _proteinPercent,
        'carbsPercent': _carbsPercent,
        'fatsPercent': _fatsPercent,
        'gymTime': _gymTime,
        'gymDays': _gymDays,
      };

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(updatedData, SetOptions(merge: true));
      await ref.read(notificationServiceProvider).reloadAllSchedules(_gymTime, _gymDays);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated!'), backgroundColor: Colors.green));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(backgroundColor: context.bg, body: Center(child: CircularProgressIndicator(color: context.primary)));

    int totalMacro = _proteinPercent + _carbsPercent + _fatsPercent;
    bool isMacroValid = totalMacro == 100;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.text), onPressed: () => context.pop()),
        title: Text('Edit Profile', style: TextStyle(color: context.text, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            _buildSectionTitle('Account'),
            _buildCompactField('Full Name', _nameController, Icons.person_outline),
            const SizedBox(height: 10),
            _buildCompactField('Email Address', _emailController, Icons.email_outlined, isEnabled: false),

            _buildSectionTitle('Body Metrics'),
            Row(
              children: [
                Expanded(child: _buildCompactField('Weight (kg)', _weightController, Icons.monitor_weight_outlined, type: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: _buildCompactField('Height (cm)', _heightController, Icons.height, type: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildCompactField('Age', _ageController, Icons.calendar_today_outlined, type: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: _buildDropdown('Gender', ['Male', 'Female'], _gender, (val) => setState(() => _gender = val!))),
              ],
            ),

            _buildSectionTitle('Preferences'),
            _buildGoalSwitch(),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildDropdown('Fitness', _fitnessLevels, _fitnessLevel, (val) => setState(() => _fitnessLevel = val!))),
                const SizedBox(width: 10),
                Expanded(child: _buildDropdown('Activity', _activityLevels, _activityLevel, (val) => setState(() => _activityLevel = val!))),
              ],
            ),

            const SizedBox(height: 15),
            _buildGymTimeTile(),
            const SizedBox(height: 10),
            _buildDayPicker(),

            _buildSectionTitle('Macro Split ($totalMacro%)'),
            _buildMacroCard(_proteinPercent, _carbsPercent, _fatsPercent, isMacroValid),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: isMacroValid ? _saveProfile : null,
                style: ElevatedButton.styleFrom(backgroundColor: context.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Align(alignment: Alignment.centerLeft, child: Text(title, style: TextStyle(color: context.text, fontSize: 13, fontWeight: FontWeight.bold))),
    );
  }

  Widget _buildCompactField(String label, TextEditingController controller, IconData icon, {bool isEnabled = true, TextInputType type = TextInputType.text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: context.textSecondary, fontSize: 11)),
          TextField(
            controller: controller, enabled: isEnabled, keyboardType: type,
            style: TextStyle(color: isEnabled ? context.text : context.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(isDense: true, border: InputBorder.none, icon: Icon(icon, size: 16, color: context.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, void Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: context.textSecondary, fontSize: 11)),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value, isDense: true, isExpanded: true,
              dropdownColor: context.surface,
              style: TextStyle(color: context.text, fontSize: 14, fontWeight: FontWeight.bold),
              items: items.map((s) => DropdownMenuItem(value: s, child: Text(s.length > 12 ? s.substring(0, 10) + '..' : s))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: _goals.map((g) {
          bool sel = _goal == g;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _goal = g),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: sel ? context.primary : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: Text(g, style: TextStyle(color: sel ? Colors.white : context.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGymTimeTile() {
    return Container(
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        dense: true,
        leading: Icon(Icons.access_time, color: context.primary, size: 20),
        title: Text('Gym Reminder Time', style: TextStyle(color: context.textSecondary, fontSize: 12)),
        trailing: Text(_gymTime, style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        onTap: () async {
          final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
          if (t != null) setState(() => _gymTime = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
        },
      ),
    );
  }

  Widget _buildDayPicker() {
    return Wrap(
      spacing: 6,
      children: _weekDays.map((d) {
        bool sel = _gymDays.contains(d);
        return GestureDetector(
          onTap: () => setState(() => sel ? _gymDays.remove(d) : _gymDays.add(d)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: sel ? context.primary : context.surface, borderRadius: BorderRadius.circular(8)),
            child: Text(d, style: TextStyle(color: sel ? Colors.white : context.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMacroCard(int p, int c, int f, bool valid) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _macroSlider('P', p, const Color(0xFF4CAF50), (v) => setState(() => _proteinPercent = v.toInt())),
          _macroSlider('C', c, const Color(0xFF2196F3), (v) => setState(() => _carbsPercent = v.toInt())),
          _macroSlider('F', f, const Color(0xFFFFC107), (v) => setState(() => _fatsPercent = v.toInt())),
        ],
      ),
    );
  }

  Widget _macroSlider(String l, int v, Color col, Function(double) onC) {
    return Row(
      children: [
        SizedBox(width: 20, child: Text(l, style: TextStyle(color: col, fontWeight: FontWeight.bold))),
        Expanded(child: SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
          child: Slider(value: v.toDouble(), min: 0, max: 100, activeColor: col, onChanged: onC),
        )),
        Text('$v%', style: TextStyle(color: context.text, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}