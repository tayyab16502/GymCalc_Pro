import 'package:isar/isar.dart';

part 'workout_history_entity.g.dart';

@collection
class WorkoutHistoryEntity {
  Id id = Isar.autoIncrement;

  @Index()
  String uid = '';

  late String exerciseName;

  late DateTime date;
  late int durationInSeconds;
  late double totalVolume;
  late double caloriesBurned;
  late int totalSets;
}