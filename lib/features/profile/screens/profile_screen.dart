import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/user_profile_entity.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/notification_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoading = true;
  UserProfileEntity? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final db = ref.read(localDbProvider);

    UserProfileEntity? localProfile = await db.getUserProfile();

    if (mounted) {
      setState(() {
        _profile = localProfile;
        _isLoading = false;
      });
    }

    _syncFromFirebase(db);
  }

  Future<void> _syncFromFirebase(db) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;

          _profile ??= UserProfileEntity()..uid = user.uid;

          _profile!.name = data['name'] ?? _profile!.name;
          _profile!.email = data['email'] ?? _profile!.email;
          _profile!.tdee = data['tdee'] ?? _profile!.tdee;
          _profile!.goal = data['goal'] ?? _profile!.goal;
          _profile!.fitnessLevel = data['fitnessLevel'] ?? _profile!.fitnessLevel;
          _profile!.activityLevel = data['activityLevel'] ?? _profile!.activityLevel;
          _profile!.weightKg = (data['weightKg'] ?? _profile!.weightKg).toDouble();
          _profile!.heightCm = (data['heightCm'] ?? _profile!.heightCm).toDouble();
          _profile!.age = data['age'] ?? _profile!.age;
          _profile!.gender = data['gender'] ?? _profile!.gender;
          _profile!.proteinPercent = data['proteinPercent'] ?? _profile!.proteinPercent;
          _profile!.carbsPercent = data['carbsPercent'] ?? _profile!.carbsPercent;
          _profile!.fatsPercent = data['fatsPercent'] ?? _profile!.fatsPercent;
          _profile!.gymTime = data['gymTime'] ?? _profile!.gymTime;
          _profile!.gymDays = List<String>.from(data['gymDays'] ?? _profile!.gymDays);

          await db.saveUserProfile(_profile!);

          _checkProfileCompletion();

          await ref.read(notificationServiceProvider).reloadAllSchedules(_profile!.gymTime, _profile!.gymDays);

          if (mounted) {
            setState(() {});
          }
        }
      } catch (e) {
      }
    }
  }

  void _checkProfileCompletion() {
    if (_profile == null) return;

    bool isComplete = _profile!.age != 0 &&
        _profile!.weightKg != 0 &&
        _profile!.heightCm != 0 &&
        _profile!.gender.isNotEmpty &&
        _profile!.gender != "Not Set";

    if (!isComplete) {
      ref.read(notificationServiceProvider).triggerAndSaveNotification(
        id: 999,
        title: 'Complete Your Profile 📋',
        body: 'Please set your age, weight, and gender to get accurate fitness results!',
        icon: Icons.edit_note_rounded,
        color: Colors.orange,
      );
    }
  }

  Future<void> _syncToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && _profile != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': _profile!.name,
          'email': _profile!.email,
          'tdee': _profile!.tdee,
          'goal': _profile!.goal,
          'fitnessLevel': _profile!.fitnessLevel,
          'activityLevel': _profile!.activityLevel,
          'weightKg': _profile!.weightKg,
          'heightCm': _profile!.heightCm,
          'age': _profile!.age,
          'gender': _profile!.gender,
          'proteinPercent': _profile!.proteinPercent,
          'carbsPercent': _profile!.carbsPercent,
          'fatsPercent': _profile!.fatsPercent,
          'gymTime': _profile!.gymTime,
          'gymDays': _profile!.gymDays,
        }, SetOptions(merge: true));
      } catch (e) {
      }
    }
  }

  Future<void> _pickImage(ImageSource source, {String? oldPathToReplace}) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);

    if (pickedFile != null && _profile != null) {
      final docDir = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(pickedFile.path)}';
      final savedImage = await File(pickedFile.path).copy('${docDir.path}/$fileName');

      setState(() {
        if (oldPathToReplace != null) {
          final updatedPaths = List<String>.from(_profile!.progressPhotoPaths);
          int index = updatedPaths.indexOf(oldPathToReplace);
          if (index != -1) {
            updatedPaths[index] = savedImage.path;
            _profile!.progressPhotoPaths = updatedPaths;
          }
        } else {
          _profile!.progressPhotoPaths = List<String>.from(_profile!.progressPhotoPaths)..add(savedImage.path);
        }
      });

      final db = ref.read(localDbProvider);
      await db.saveUserProfile(_profile!);

      if (oldPathToReplace != null) {
        try {
          final oldFile = File(oldPathToReplace);
          if (await oldFile.exists()) await oldFile.delete();
        } catch (e) {}
      }
    }
  }

  void _deletePhoto(String path) async {
    if (_profile != null) {
      setState(() {
        final updatedPaths = List<String>.from(_profile!.progressPhotoPaths);
        updatedPaths.remove(path);
        _profile!.progressPhotoPaths = updatedPaths;
      });

      final db = ref.read(localDbProvider);
      await db.saveUserProfile(_profile!);

      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {}
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_rounded, color: context.primary),
                title: Text('Take a Photo', style: TextStyle(color: context.text)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_rounded, color: context.primary),
                title: Text('Choose from Gallery', style: TextStyle(color: context.text)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPhotoOptions(String path) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_rounded, color: context.primary),
                title: Text('Retake Photo', style: TextStyle(color: context.text)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera, oldPathToReplace: path);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                title: const Text('Delete Photo', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(context);
                  _deletePhoto(path);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSignOut() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to sign out?', style: TextStyle(color: context.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: context.primary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AwesomeNotifications().cancelAll();
      await ref.read(authServiceProvider).signOut();
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: context.bg,
        body: Center(child: CircularProgressIndicator(color: context.primary)),
      );
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        title: Text('My Profile', style: TextStyle(color: context.text, fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_rounded, color: context.primary),
            onPressed: () async {
              await context.push('/settings');
              await _loadProfile();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: _handleSignOut,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: context.primary.withOpacity(0.5), width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: context.primary.withOpacity(0.15),
                      child: Icon(Icons.person_rounded, size: 36, color: context.primary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_profile?.name ?? 'User', style: TextStyle(color: context.text, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                        const SizedBox(height: 2),
                        Text(_profile?.email ?? 'No email set', style: TextStyle(color: context.textSecondary, fontSize: 13, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: context.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('TDEE: ${_profile?.tdee == 0 ? "Not Set" : "${_profile?.tdee} kcal"}', style: TextStyle(color: context.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                _buildCompactMetric('Weight', _profile?.weightKg == 0 ? 'Not Set' : '${_profile?.weightKg} kg'),
                _buildCompactMetric('Height', _profile?.heightCm == 0 ? 'Not Set' : '${_profile?.heightCm} cm'),
                _buildCompactMetric('Age', _profile?.age == 0 ? 'Not Set' : '${_profile?.age} yrs'),
                _buildCompactMetric('Gender', (_profile?.gender == null || _profile!.gender.isEmpty) ? 'Not Set' : _profile!.gender),
              ],
            ),
            const SizedBox(height: 20),

            Text('Fitness & Goals', style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildCompactGoal(Icons.track_changes_rounded, 'Goal', _profile?.goal ?? 'Not Set')),
                      Expanded(child: _buildCompactGoal(Icons.fitness_center_rounded, 'Level', _profile?.fitnessLevel.toUpperCase() ?? 'NOT SET')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildCompactGoal(Icons.directions_run_rounded, 'Activity', _profile?.activityLevel ?? 'Not Set')),
                      Expanded(child: _buildCompactGoal(Icons.access_time_rounded, 'Time', _profile?.gymTime ?? 'Not Set')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCompactGoal(Icons.calendar_month_rounded, 'Gym Days', (_profile == null || _profile!.gymDays.isEmpty) ? 'Not set' : _profile!.gymDays.join(', ')),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text('Macro Split', style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMacroCircle('Protein', _profile?.proteinPercent ?? 0, const Color(0xFF4CAF50)),
                  _buildMacroCircle('Carbs', _profile?.carbsPercent ?? 0, const Color(0xFF2196F3)),
                  _buildMacroCircle('Fats', _profile?.fatsPercent ?? 0, const Color(0xFFFFC107)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text('Progress Photos', style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: _showImagePickerOptions,
                    child: Container(
                      width: 90,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: context.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.primary.withOpacity(0.3), width: 2, style: BorderStyle.solid),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_rounded, color: context.primary, size: 28),
                          const SizedBox(height: 6),
                          Text('Add New', style: TextStyle(color: context.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  ...(_profile?.progressPhotoPaths.reversed ?? []).map((path) => GestureDetector(
                    onTap: () => _showPhotoOptions(path),
                    child: Container(
                      width: 90,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                          color: context.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                          ]
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(path),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image_rounded, color: context.textSecondary),
                        ),
                      ),
                    ),
                  )).toList(),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMetric(String title, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: context.textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(value, textAlign: TextAlign.center, style: TextStyle(color: context.text, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactGoal(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
              Text(value, style: TextStyle(color: context.text, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacroCircle(String title, int percent, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 55,
              height: 55,
              child: CircularProgressIndicator(
                value: percent == 0 ? 0 : percent / 100,
                color: color,
                backgroundColor: context.bg,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
              ),
            ),
            Text(percent == 0 ? '-' : '$percent%', style: TextStyle(color: context.text, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}