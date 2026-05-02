import 'package:isar/isar.dart';

part 'user_profile_entity.g.dart';

@collection
class UserProfileEntity {
  Id id = Isar.autoIncrement;

  late String uid;
  late String name;
  late String email;
  late String gender;
  late int age;
  late double weightKg;
  late double heightCm;
  late String fitnessLevel;
  late String activityLevel;
  late String goal;
  late int tdee;
  late int proteinPercent;
  late int carbsPercent;
  late int fatsPercent;
  List<String> progressPhotoPaths = [];
  String gymTime = '';
  List<String> gymDays = [];
  bool waterReminders = true;
  bool mealReminders = true;
  bool workoutReminders = true;
  bool weeklyReports = true;
}