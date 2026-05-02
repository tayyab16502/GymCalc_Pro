import 'package:isar/isar.dart';

part 'notification_entity.g.dart';

@collection
class NotificationEntity {
  Id id = Isar.autoIncrement;

  late String title;
  late String body;
  late DateTime timestamp;
  late bool isRead;
  late String type;
}