import 'dart:io';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../main.dart';
import '../../models/user_profile_entity.dart';
import '../../models/meal_log_entity.dart';
import '../../models/workout_history_entity.dart';
import '../../models/water_log_entity.dart';

class SyncState {
  final double progress;
  final bool isSyncing;
  final bool isComplete;
  SyncState({this.progress = 0.0, this.isSyncing = false, this.isComplete = false});
}

class SyncNotifier extends StateNotifier<SyncState> {
  final Ref ref;

  SyncNotifier(this.ref) : super(SyncState()) {
    Future.microtask(() => startSync());
  }

  Future<void> startSync() async {
    if (state.isSyncing) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      bool isComplete = prefs.getBool('is_assets_synced') ?? false;

      if (isComplete) {
        state = SyncState(progress: 1.0, isSyncing: false, isComplete: true);
        return;
      }

      state = SyncState(progress: state.progress, isSyncing: true, isComplete: false);

      final db = ref.read(localDbProvider);
      final exercises = await db.searchExercises('', 'All');
      final docDir = await getApplicationDocumentsDirectory();
      final imageDir = Directory('${docDir.path}/exercise_images');

      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      List<String> allFilenames = [];
      for (var ex in exercises) {
        if (ex.gifUrl.isNotEmpty) {
          allFilenames.add(ex.gifUrl);
          allFilenames.add(ex.gifUrl.replaceAll('0.jpg', '1.jpg'));
        }
      }

      allFilenames = allFilenames.toSet().toList();
      final total = allFilenames.length;

      if (total == 0) {
        await prefs.setBool('is_assets_synced', true);
        state = SyncState(progress: 1.0, isSyncing: false, isComplete: true);
        return;
      }

      int downloadedOrExists = 0;
      int chunkSize = 5;

      for (int i = 0; i < total; i += chunkSize) {
        if (!mounted) return;

        final chunk = allFilenames.skip(i).take(chunkSize);
        await Future.wait(chunk.map((filename) => _downloadFile(filename, imageDir.path)));

        downloadedOrExists += chunk.length;

        double currProgress = (downloadedOrExists / total).clamp(0.0, 1.0);
        state = SyncState(progress: currProgress, isSyncing: true, isComplete: false);
      }

      await prefs.setBool('is_assets_synced', true);
      state = SyncState(progress: 1.0, isSyncing: false, isComplete: true);

    } catch (e) {
      state = SyncState(progress: state.progress, isSyncing: false, isComplete: false);
    }
  }

  Future<void> _downloadFile(String filename, String dirPath) async {
    final file = File('$dirPath/$filename');

    if (await file.exists() && await file.length() > 0) return;

    try {
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      final url = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/$filename';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      }
    } catch (e) {
    }
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  return SyncNotifier(ref);
});

class FirestoreProfileSyncService {
  final Ref ref;
  StreamSubscription? _authSub;
  StreamSubscription? _profileSub;
  StreamSubscription? _mealsSub;
  StreamSubscription? _workoutsSub;
  StreamSubscription? _waterSub;

  FirestoreProfileSyncService(this.ref) {
    _init();
  }

  void _init() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _startSyncingAll(user.uid);
      } else {
        _stopSyncingAll();
      }
    });
  }

  void _startSyncingAll(String uid) {
    _stopSyncingAll();
    final localDb = ref.read(localDbProvider);

    // 1. Profile Sync Listener
    _profileSub = FirebaseFirestore.instance.collection('users').doc(uid).snapshots().listen((snapshot) async {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        final profile = UserProfileEntity()
          ..uid = uid
          ..name = data['name'] ?? 'User'
          ..email = data['email'] ?? ''
          ..tdee = data['tdee'] ?? 2400
          ..goal = data['goal'] ?? 'Maintain'
          ..fitnessLevel = data['fitnessLevel'] ?? 'intermediate'
          ..activityLevel = data['activityLevel'] ?? 'Moderately Active'
          ..weightKg = (data['weightKg'] ?? 70.0).toDouble()
          ..heightCm = (data['heightCm'] ?? 170.0).toDouble()
          ..age = data['age'] ?? 25
          ..gender = data['gender'] ?? 'Male'
          ..proteinPercent = data['proteinPercent'] ?? 30
          ..carbsPercent = data['carbsPercent'] ?? 40
          ..fatsPercent = data['fatsPercent'] ?? 30
          ..gymTime = data['gymTime'] ?? '18:00'
          ..gymDays = List<String>.from(data['gymDays'] ?? []);

        await localDb.saveUserProfile(profile);
      }
    });

    // 2. Meal Logs Sync Listener
    _mealsSub = FirebaseFirestore.instance.collection('users').doc(uid).collection('meal_logs').snapshots().listen((snapshot) async {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final log = MealLogEntity()
          ..uid = uid
          ..mealType = data['mealType'] ?? 'Breakfast'
          ..quantityMultiplier = (data['quantityMultiplier'] ?? 1.0).toDouble()
          ..totalCalories = (data['totalCalories'] ?? 0.0).toDouble()
          ..totalProtein = (data['totalProtein'] ?? 0.0).toDouble()
          ..totalCarbs = (data['totalCarbs'] ?? 0.0).toDouble()
          ..totalFat = (data['totalFat'] ?? 0.0).toDouble()
          ..date = DateTime.parse(data['date']);

        await localDb.saveMealLogFromSync(log);
      }
    });

    // 3. Workout History Sync Listener
    _workoutsSub = FirebaseFirestore.instance.collection('users').doc(uid).collection('workout_history').snapshots().listen((snapshot) async {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final history = WorkoutHistoryEntity()
          ..uid = uid
          ..durationInSeconds = data['durationInSeconds'] ?? 0
          ..totalVolume = (data['totalVolume'] ?? 0.0).toDouble()
          ..caloriesBurned = (data['caloriesBurned'] ?? 0.0).toDouble()
          ..totalSets = data['totalSets'] ?? 0
          ..date = DateTime.parse(data['date']);

        await localDb.saveWorkoutHistoryFromSync(history);
      }
    });

    // 4. Water Logs Sync Listener
    _waterSub = FirebaseFirestore.instance.collection('users').doc(uid).collection('water_logs').snapshots().listen((snapshot) async {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final log = WaterLogEntity()
          ..uid = uid
          ..amountMl = data['amountMl'] ?? 0
          ..date = DateTime.parse(data['date']);

        await localDb.saveWaterLogFromSync(log);
      }
    });
  }

  void _stopSyncingAll() {
    _profileSub?.cancel();
    _mealsSub?.cancel();
    _workoutsSub?.cancel();
    _waterSub?.cancel();
  }

  void dispose() {
    _authSub?.cancel();
    _stopSyncingAll();
  }
}

final firestoreProfileSyncProvider = Provider<FirestoreProfileSyncService>((ref) {
  final service = FirestoreProfileSyncService(ref);
  ref.onDispose(() => service.dispose());
  return service;
});