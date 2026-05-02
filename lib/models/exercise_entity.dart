import 'package:isar/isar.dart';

part 'exercise_entity.g.dart';

@collection
class ExerciseEntity {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String exerciseId;

  @Index(type: IndexType.value, caseSensitive: false)
  late String name;

  @Index(type: IndexType.value)
  late String bodyPart;

  late String targetMuscle;

  @Index(type: IndexType.value)
  late String equipment;

  late String gifUrl;

  late List<String> instructions;

  late double metValue;

  late String level;

  late String category;
}