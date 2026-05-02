import 'package:isar/isar.dart';
import 'food_item_entity.dart';

part 'meal_log_entity.g.dart';

@collection
class MealLogEntity {
  Id id = Isar.autoIncrement;

  @Index()
  String uid = '';

  @Index()
  late DateTime date;

  late String mealType;

  final foodItem = IsarLink<FoodItemEntity>();

  late double quantityMultiplier;

  late double totalCalories;
  late double totalProtein;
  late double totalCarbs;
  late double totalFat;
}