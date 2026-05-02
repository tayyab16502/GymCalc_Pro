import 'package:isar/isar.dart';

part 'app_notification_entity.g.dart';

@collection
class AppNotificationEntity {
  Id id = Isar.autoIncrement;

  @Index()
  String uid = '';

  late String title;
  late String description;
  late DateTime date;
  late int iconCode;
  late int colorValue;
  bool isRead = false;
}