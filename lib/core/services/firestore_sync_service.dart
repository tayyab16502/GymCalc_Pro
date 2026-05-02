import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:isar/isar.dart';
import '../../../main.dart';
import '../../../models/user_profile_entity.dart';
import '../../../models/meal_log_entity.dart';
import '../../../models/workout_history_entity.dart';
import '../../../models/water_log_entity.dart';

class FirestoreSyncState {
  final bool isSyncing;
  final double progress;
  final bool isComplete;

  FirestoreSyncState({
    this.isSyncing = false,
    this.progress = 0.0,
    this.isComplete = true,
  });

  FirestoreSyncState copyWith({bool? isSyncing, double? progress, bool? isComplete}) {
    return FirestoreSyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      progress: progress ?? this.progress,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

final firestoreSyncProvider = StateNotifierProvider<FirestoreSyncNotifier, FirestoreSyncState>((ref) {
  return FirestoreSyncNotifier(ref);
});

class FirestoreSyncNotifier extends StateNotifier<FirestoreSyncState> {
  final Ref ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirestoreSyncNotifier(this.ref) : super(FirestoreSyncState());

  Future<void> syncDataToCloud() async {
    final user = _auth.currentUser;
    if (user == null) return;

    state = state.copyWith(isSyncing: true, progress: 0.1, isComplete: false);

    try {
      final localDb = ref.read(localDbProvider);

      final profile = await localDb.getUserProfile();
      if (profile != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': profile.name,
          'tdee': profile.tdee,
          'goal': profile.goal,
          'fitnessLevel': profile.fitnessLevel,
          'activityLevel': profile.activityLevel,
          'weightKg': profile.weightKg,
          'heightCm': profile.heightCm,
          'age': profile.age,
          'gender': profile.gender,
          'proteinPercent': profile.proteinPercent,
          'carbsPercent': profile.carbsPercent,
          'fatsPercent': profile.fatsPercent,
          'gymTime': profile.gymTime,
          'gymDays': profile.gymDays,
          'lastSynced': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      state = state.copyWith(progress: 0.3);

      final workouts = await localDb.getAllWorkoutHistory();
      final batch = _firestore.batch();
      for (var workout in workouts) {
        final docRef = _firestore.collection('users').doc(user.uid).collection('workouts').doc(workout.id.toString());
        batch.set(docRef, {
          'date': workout.date.toIso8601String(),
          'durationInSeconds': workout.durationInSeconds,
          'totalVolume': workout.totalVolume,
          'caloriesBurned': workout.caloriesBurned,
          'totalSets': workout.totalSets,
        }, SetOptions(merge: true));
      }
      await batch.commit();

      state = state.copyWith(progress: 0.6);

      final meals = await localDb.getAllMealLogs();
      final mealBatch = _firestore.batch();
      for (var meal in meals) {
        final docRef = _firestore.collection('users').doc(user.uid).collection('meals').doc(meal.id.toString());
        mealBatch.set(docRef, {
          'date': meal.date.toIso8601String(),
          'mealType': meal.mealType,
          'quantityMultiplier': meal.quantityMultiplier,
          'totalCalories': meal.totalCalories,
          'totalProtein': meal.totalProtein,
          'totalCarbs': meal.totalCarbs,
          'totalFat': meal.totalFat,
        }, SetOptions(merge: true));
      }
      await mealBatch.commit();

      state = state.copyWith(progress: 0.8);

      final isar = await localDb.db;
      final waterLogs = await isar.collection<WaterLogEntity>().filter().uidEqualTo(user.uid).findAll();
      final waterBatch = _firestore.batch();
      for (var log in waterLogs) {
        final docRef = _firestore.collection('users').doc(user.uid).collection('water').doc(log.id.toString());
        waterBatch.set(docRef, {
          'date': log.date.toIso8601String(),
          'amountMl': log.amountMl,
        }, SetOptions(merge: true));
      }
      await waterBatch.commit();

      state = state.copyWith(progress: 1.0, isSyncing: false, isComplete: true);

    } catch (e) {
      state = state.copyWith(isSyncing: false, isComplete: false);
    }
  }

  Future<void> restoreDataFromCloud() async {
    final user = _auth.currentUser;
    if (user == null) return;

    state = state.copyWith(isSyncing: true, progress: 0.1, isComplete: false);

    try {
      final localDb = ref.read(localDbProvider);

      final profileDoc = await _firestore.collection('users').doc(user.uid).get();
      if (profileDoc.exists && profileDoc.data() != null) {
        final data = profileDoc.data()!;
        var profile = await localDb.getUserProfile() ?? UserProfileEntity();

        profile.name = data['name'] ?? profile.name;
        profile.tdee = data['tdee'] ?? profile.tdee;
        profile.goal = data['goal'] ?? profile.goal;
        profile.fitnessLevel = data['fitnessLevel'] ?? profile.fitnessLevel;
        profile.activityLevel = data['activityLevel'] ?? profile.activityLevel;
        profile.weightKg = (data['weightKg'] ?? profile.weightKg).toDouble();
        profile.heightCm = (data['heightCm'] ?? profile.heightCm).toDouble();
        profile.age = data['age'] ?? profile.age;
        profile.gender = data['gender'] ?? profile.gender;
        profile.proteinPercent = data['proteinPercent'] ?? profile.proteinPercent;
        profile.carbsPercent = data['carbsPercent'] ?? profile.carbsPercent;
        profile.fatsPercent = data['fatsPercent'] ?? profile.fatsPercent;
        profile.gymTime = data['gymTime'] ?? profile.gymTime;
        profile.gymDays = List<String>.from(data['gymDays'] ?? profile.gymDays);

        await localDb.saveUserProfile(profile);
      }

      state = state.copyWith(progress: 0.4);

      final workoutsSnapshot = await _firestore.collection('users').doc(user.uid).collection('workouts').get();
      for (var doc in workoutsSnapshot.docs) {
        final data = doc.data();
        final workout = WorkoutHistoryEntity()
          ..date = DateTime.parse(data['date'])
          ..durationInSeconds = data['durationInSeconds']
          ..totalVolume = (data['totalVolume'] ?? 0).toDouble()
          ..caloriesBurned = (data['caloriesBurned'] ?? 0).toDouble()
          ..totalSets = data['totalSets'];

        await localDb.saveWorkoutHistoryFromSync(workout);
      }

      state = state.copyWith(progress: 0.7);

      final mealsSnapshot = await _firestore.collection('users').doc(user.uid).collection('meals').get();
      for(var doc in mealsSnapshot.docs){
        final data = doc.data();
        final meal = MealLogEntity()
          ..date = DateTime.parse(data['date'])
          ..mealType = data['mealType']
          ..quantityMultiplier = (data['quantityMultiplier'] ?? 1.0).toDouble()
          ..totalCalories = (data['totalCalories'] ?? 0).toDouble()
          ..totalProtein = (data['totalProtein'] ?? 0).toDouble()
          ..totalCarbs = (data['totalCarbs'] ?? 0).toDouble()
          ..totalFat = (data['totalFat'] ?? 0).toDouble();

        await localDb.saveMealLogFromSync(meal);
      }

      state = state.copyWith(progress: 0.9);

      final waterSnapshot = await _firestore.collection('users').doc(user.uid).collection('water').get();
      for(var doc in waterSnapshot.docs){
        final data = doc.data();
        final water = WaterLogEntity()
          ..date = DateTime.parse(data['date'])
          ..amountMl = data['amountMl'];

        await localDb.saveWaterLogFromSync(water);
      }

      state = state.copyWith(progress: 1.0, isSyncing: false, isComplete: true);

    } catch (e) {
      state = state.copyWith(isSyncing: false, isComplete: false);
    }
  }
}