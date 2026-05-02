import 'package:isar/isar.dart';

part 'exercise_progress_entity.g.dart';

@collection
class ExerciseProgressEntity {
  Id id = Isar.autoIncrement;

  @Index()
  String uid = '';

  @Index(unique: true, replace: true)
  late String exerciseId;

  late double lastWeightLifted;
  late int sessionsAtCurrentWeight;
}