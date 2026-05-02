import 'package:isar/isar.dart';

part 'water_log_entity.g.dart';

@collection
class WaterLogEntity {
  Id id = Isar.autoIncrement;

  @Index()
  String uid = '';

  @Index()
  late DateTime date;

  late int amountMl;
}