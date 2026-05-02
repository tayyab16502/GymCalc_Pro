import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/exercise_entity.dart';
import '../../models/workout_history_entity.dart';
import '../../models/user_profile_entity.dart';
import '../../models/exercise_progress_entity.dart';
import '../../models/app_notification_entity.dart';
import '../../models/food_item_entity.dart';
import '../../models/meal_log_entity.dart';
import '../../models/water_log_entity.dart';

class LocalDbService {
  late Future<Isar> db;

  LocalDbService() {
    db = initDb();
  }

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'temp_user_123';

  Future<Isar> initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final isar = await Isar.open(
      [
        ExerciseEntitySchema,
        WorkoutHistoryEntitySchema,
        UserProfileEntitySchema,
        ExerciseProgressEntitySchema,
        AppNotificationEntitySchema,
        FoodItemEntitySchema,
        MealLogEntitySchema,
        WaterLogEntitySchema
      ],
      directory: dir.path,
    );

    await _seedExercisesIfEmpty(isar);
    await _seedDummyProfileIfEmpty(isar);
    await _seedNotificationsIfEmpty(isar);
    return isar;
  }

  Future<void> _seedDummyProfileIfEmpty(Isar isar) async {
    final count = await isar.collection<UserProfileEntity>().filter().uidEqualTo(_uid).count();
    if (count == 0) {
      final profile = UserProfileEntity()
        ..uid = _uid
        ..name = 'User'
        ..email = ''
        ..gender = 'Male'
        ..age = 25
        ..weightKg = 70.0
        ..heightCm = 175.0
        ..fitnessLevel = 'intermediate'
        ..activityLevel = 'Moderately Active'
        ..goal = 'Maintain'
        ..tdee = 2400
        ..proteinPercent = 30
        ..carbsPercent = 40
        ..fatsPercent = 30
        ..gymTime = '18:00'
        ..gymDays = [];

      await isar.writeTxn(() async {
        await isar.collection<UserProfileEntity>().put(profile);
      });
    }
  }

  double _calculateMetValue(Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString().toLowerCase();
    final category = (item['category'] ?? '').toString().toLowerCase();
    final equipment = (item['equipment'] ?? '').toString().toLowerCase();

    if (category.contains('cardio') || name.contains('run') || name.contains('treadmill')) return 9.8;
    if (name.contains('cycle') || name.contains('bike') || equipment.contains('bike')) return 8.0;
    if (name.contains('swim')) return 9.0;
    if (name.contains('jump') || name.contains('plyo') || name.contains('burpee')) return 12.0;
    if (name.contains('walk')) return 3.5;
    if (category == 'stretching' || category == 'yoga') return 2.5;
    if (equipment == 'body only' || equipment == 'bodyweight') return 6.0;
    return 5.0;
  }

  Future<void> _seedExercisesIfEmpty(Isar isar) async {
    final count = await isar.collection<ExerciseEntity>().count();
    if (count == 0) {
      final String response = await rootBundle.loadString('assets/data/exercises.json');
      final List<dynamic> data = json.decode(response);

      final exercises = data.map((item) {
        final primaryMuscles = List<String>.from(item['primaryMuscles'] ?? []);
        final images = List<String>.from(item['images'] ?? []);
        final muscleName = primaryMuscles.isNotEmpty ? primaryMuscles.first : 'Other';

        return ExerciseEntity()
          ..exerciseId = item['id'] ?? ''
          ..name = item['name'] ?? ''
          ..bodyPart = muscleName
          ..targetMuscle = muscleName
          ..equipment = item['equipment'] ?? 'body only'
          ..gifUrl = images.isNotEmpty ? images.first : ''
          ..instructions = List<String>.from(item['instructions'] ?? [])
          ..metValue = _calculateMetValue(item)
          ..level = item['level'] ?? 'beginner'
          ..category = item['category'] ?? 'strength';
      }).toList();

      await isar.writeTxn(() async {
        await isar.collection<ExerciseEntity>().putAll(exercises);
      });
    }
  }

  Future<void> _seedNotificationsIfEmpty(Isar isar) async {
    final count = await isar.collection<AppNotificationEntity>().filter().uidEqualTo(_uid).count();
    if (count == 0) {
      final now = DateTime.now();
      final notifs = [
        AppNotificationEntity()
          ..uid = _uid
          ..title = 'Welcome to GymCalc Pro! 🎉'
          ..description = 'Your fitness journey starts today. Let\'s crush those goals!'
          ..date = now
          ..iconCode = Icons.celebration.codePoint
          ..colorValue = Colors.amber.value
          ..isRead = false,
      ];
      await isar.writeTxn(() async {
        await isar.collection<AppNotificationEntity>().putAll(notifs);
      });
    }
  }

  Future<void> saveNotification(AppNotificationEntity notification) async {
    notification.uid = _uid;
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.collection<AppNotificationEntity>().put(notification);
    });
  }

  Future<void> deleteNotification(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.collection<AppNotificationEntity>().delete(id);
    });
  }

  Future<List<AppNotificationEntity>> getAllNotifications() async {
    final isar = await db;
    return await isar.collection<AppNotificationEntity>().filter().uidEqualTo(_uid).sortByDateDesc().findAll();
  }

  Future<int> getUnreadNotificationCount() async {
    final isar = await db;
    return await isar.collection<AppNotificationEntity>().filter().uidEqualTo(_uid).and().isReadEqualTo(false).count();
  }

  Future<void> markNotificationAsRead(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      final notif = await isar.collection<AppNotificationEntity>().get(id);
      if (notif != null && notif.uid == _uid) {
        notif.isRead = true;
        await isar.collection<AppNotificationEntity>().put(notif);
      }
    });
  }

  Future<void> markAllNotificationsAsRead() async {
    final isar = await db;
    final unreadNotifs = await isar.collection<AppNotificationEntity>().filter().uidEqualTo(_uid).and().isReadEqualTo(false).findAll();
    await isar.writeTxn(() async {
      for (var notif in unreadNotifs) {
        notif.isRead = true;
        await isar.collection<AppNotificationEntity>().put(notif);
      }
    });
  }

  Future<UserProfileEntity?> getUserProfile() async {
    final isar = await db;
    return await isar.collection<UserProfileEntity>().filter().uidEqualTo(_uid).findFirst();
  }

  Future<void> saveUserProfile(UserProfileEntity profile) async {
    profile.uid = _uid;
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.collection<UserProfileEntity>().put(profile);
    });

    FirebaseFirestore.instance.collection('users').doc(_uid).set({
      'name': profile.name,
      'email': profile.email,
      'gender': profile.gender,
      'age': profile.age,
      'weightKg': profile.weightKg,
      'heightCm': profile.heightCm,
      'fitnessLevel': profile.fitnessLevel,
      'activityLevel': profile.activityLevel,
      'goal': profile.goal,
      'tdee': profile.tdee,
      'proteinPercent': profile.proteinPercent,
      'carbsPercent': profile.carbsPercent,
      'fatsPercent': profile.fatsPercent,
      'gymTime': profile.gymTime,
      'gymDays': profile.gymDays,
    }, SetOptions(merge: true));
  }

  Future<List<ExerciseEntity>> searchExercises(String query, String filter) async {
    final isar = await db;
    List<ExerciseEntity> results;

    if (filter == 'All') {
      results = await isar.collection<ExerciseEntity>().where().findAll();
    } else {
      List<String> targetMuscles = _getMusclesForCategory(filter);
      results = await isar.collection<ExerciseEntity>()
          .filter()
          .anyOf(targetMuscles, (q, String muscle) => q.bodyPartEqualTo(muscle))
          .findAll();
    }

    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      results = results.where((e) => e.name.toLowerCase().contains(lowerQuery)).toList();
    }
    return results;
  }

  List<String> _getMusclesForCategory(String category) {
    switch (category) {
      case 'Chest': return ['chest'];
      case 'Back': return ['lower back', 'middle back', 'lats', 'traps'];
      case 'Legs': return ['quadriceps', 'hamstrings', 'calves', 'glutes', 'abductors', 'adductors'];
      case 'Shoulders': return ['shoulders', 'neck'];
      case 'Arms': return ['biceps', 'triceps', 'forearms'];
      case 'Abdominals': return ['abdominals'];
      default: return [];
    }
  }

  Future<void> saveWorkoutHistory(WorkoutHistoryEntity history) async {
    history.uid = _uid;
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.collection<WorkoutHistoryEntity>().put(history);
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('workout_history')
        .doc(history.date.millisecondsSinceEpoch.toString())
        .set({
      'caloriesBurned': history.caloriesBurned,
      'durationInSeconds': history.durationInSeconds,
      'totalVolume': history.totalVolume,
      'totalSets': history.totalSets,
      'date': history.date.toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> saveWorkoutHistoryFromSync(WorkoutHistoryEntity history) async {
    history.uid = _uid;
    final isar = await db;
    final existing = await isar.collection<WorkoutHistoryEntity>().filter().uidEqualTo(_uid).and().dateEqualTo(history.date).findFirst();
    if(existing == null){
      await isar.writeTxn(() async {
        await isar.collection<WorkoutHistoryEntity>().put(history);
      });
    }
  }

  Future<double> getTodayCaloriesBurned() async {
    final isar = await db;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final todayWorkouts = await isar.collection<WorkoutHistoryEntity>()
        .filter()
        .uidEqualTo(_uid)
        .and()
        .dateGreaterThan(startOfDay, include: true)
        .and()
        .dateLessThan(endOfDay, include: true)
        .findAll();

    double totalCalories = 0;
    for (var w in todayWorkouts) {
      totalCalories += w.caloriesBurned;
    }
    return totalCalories;
  }

  Future<List<WorkoutHistoryEntity>> getAllWorkoutHistory() async {
    final isar = await db;
    return await isar.collection<WorkoutHistoryEntity>().filter().uidEqualTo(_uid).sortByDateDesc().findAll();
  }

  Future<int> getUserStreak() async {
    final isar = await db;
    final workouts = await isar.collection<WorkoutHistoryEntity>().filter().uidEqualTo(_uid).sortByDateDesc().findAll();
    if (workouts.isEmpty) return 0;

    int streak = 0;
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    DateTime? lastDate;

    for (var w in workouts) {
      DateTime wDate = DateTime(w.date.year, w.date.month, w.date.day);

      if (lastDate == null) {
        int diffToToday = today.difference(wDate).inDays;
        if (diffToToday == 0 || diffToToday == 1) {
          streak++;
          lastDate = wDate;
        } else {
          return 0;
        }
      } else {
        int diffToLast = lastDate.difference(wDate).inDays;
        if (diffToLast == 1) {
          streak++;
          lastDate = wDate;
        } else if (diffToLast == 0) {
          continue;
        } else {
          break;
        }
      }
    }
    return streak;
  }

  Future<ExerciseProgressEntity?> getExerciseProgress(String exerciseId) async {
    final isar = await db;
    return await isar.collection<ExerciseProgressEntity>().filter().uidEqualTo(_uid).and().exerciseIdEqualTo(exerciseId).findFirst();
  }

  Future<void> saveExerciseWeight(String exerciseId, double sessionMaxWeight) async {
    final isar = await db;
    await isar.writeTxn(() async {
      final existing = await isar.collection<ExerciseProgressEntity>().filter().uidEqualTo(_uid).and().exerciseIdEqualTo(exerciseId).findFirst();

      if (existing != null) {
        if (sessionMaxWeight == existing.lastWeightLifted) {
          existing.sessionsAtCurrentWeight += 1;
          await isar.collection<ExerciseProgressEntity>().put(existing);
        } else if (sessionMaxWeight > existing.lastWeightLifted) {
          existing.lastWeightLifted = sessionMaxWeight;
          existing.sessionsAtCurrentWeight = 1;
          await isar.collection<ExerciseProgressEntity>().put(existing);
        }
      } else {
        final newProgress = ExerciseProgressEntity()
          ..uid = _uid
          ..exerciseId = exerciseId
          ..lastWeightLifted = sessionMaxWeight
          ..sessionsAtCurrentWeight = 1;
        await isar.collection<ExerciseProgressEntity>().put(newProgress);
      }
    });
  }

  Future<FoodItemEntity> saveFoodItem(FoodItemEntity food) async {
    final isar = await db;
    final existing = await isar.collection<FoodItemEntity>().filter().nameEqualTo(food.name).findFirst();
    if (existing != null) {
      return existing;
    } else {
      await isar.writeTxn(() async {
        await isar.collection<FoodItemEntity>().put(food);
      });
      return food;
    }
  }

  Future<List<FoodItemEntity>> getRecentFoods() async {
    final isar = await db;
    final allFoods = await isar.collection<FoodItemEntity>().where().findAll();
    return allFoods.reversed.take(20).toList();
  }

  Future<void> saveMealLog(MealLogEntity log) async {
    log.uid = _uid;
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.collection<MealLogEntity>().put(log);
      await log.foodItem.save();
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('meal_logs')
        .doc(log.date.millisecondsSinceEpoch.toString())
        .set({
      'foodName': log.foodItem.value?.name ?? 'Unknown',
      'totalCalories': log.totalCalories,
      'totalProtein': log.totalProtein,
      'totalCarbs': log.totalCarbs,
      'totalFat': log.totalFat,
      'mealType': log.mealType,
      'date': log.date.toIso8601String(),
      'quantityMultiplier': log.quantityMultiplier,
    }, SetOptions(merge: true));
  }

  Future<void> saveMealLogFromSync(MealLogEntity log) async {
    log.uid = _uid;
    final isar = await db;
    final existing = await isar.collection<MealLogEntity>().filter().uidEqualTo(_uid).and().dateEqualTo(log.date).findFirst();
    if(existing == null){
      await isar.writeTxn(() async {
        await isar.collection<MealLogEntity>().put(log);
      });
    }
  }

  Future<List<MealLogEntity>> getDailyMealLogs(DateTime date) async {
    final isar = await db;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return await isar.collection<MealLogEntity>()
        .filter()
        .uidEqualTo(_uid)
        .and()
        .dateGreaterThan(startOfDay, include: true)
        .and()
        .dateLessThan(endOfDay, include: true)
        .findAll();
  }

  Future<List<MealLogEntity>> getAllMealLogs() async {
    final isar = await db;
    return await isar.collection<MealLogEntity>().filter().uidEqualTo(_uid).findAll();
  }

  Future<double> getTodayCaloriesConsumed() async {
    final meals = await getDailyMealLogs(DateTime.now());
    double total = 0;
    for (var m in meals) {
      total += m.totalCalories;
    }
    return total;
  }

  Future<Map<String, double>> getTodayMacros() async {
    final meals = await getDailyMealLogs(DateTime.now());
    double p = 0, c = 0, f = 0;
    for (var m in meals) {
      p += m.totalProtein;
      c += m.totalCarbs;
      f += m.totalFat;
    }
    return {'protein': p, 'carbs': c, 'fat': f};
  }

  Future<void> addWaterIntake(int ml) async {
    final isar = await db;
    final log = WaterLogEntity()
      ..uid = _uid
      ..date = DateTime.now()
      ..amountMl = ml;

    await isar.writeTxn(() async {
      await isar.collection<WaterLogEntity>().put(log);
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('water_logs')
        .doc(log.date.millisecondsSinceEpoch.toString())
        .set({
      'amountMl': log.amountMl,
      'date': log.date.toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> saveWaterLogFromSync(WaterLogEntity log) async {
    log.uid = _uid;
    final isar = await db;
    final existing = await isar.collection<WaterLogEntity>().filter().uidEqualTo(_uid).and().dateEqualTo(log.date).findFirst();
    if(existing == null){
      await isar.writeTxn(() async {
        await isar.collection<WaterLogEntity>().put(log);
      });
    }
  }

  Future<int> getTodayWaterIntake() async {
    final isar = await db;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final logs = await isar.collection<WaterLogEntity>()
        .filter()
        .uidEqualTo(_uid)
        .and()
        .dateGreaterThan(startOfDay, include: true)
        .and()
        .dateLessThan(endOfDay, include: true)
        .findAll();

    int total = 0;
    for (var log in logs) {
      total += log.amountMl;
    }
    return total;
  }
}