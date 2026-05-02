import 'package:isar/isar.dart';

part 'food_item_entity.g.dart';

@collection
class FoodItemEntity {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  @Index(type: IndexType.value)
  String? barcode;

  late String servingSize;
  late double calories;
  late double protein;
  late double carbs;
  late double sugars;
  late double fiber;
  late double fat;
  late double saturatedFat;
  late double transFat;
  late double sodium;
  late double cholesterol;

  late String category;
  late bool isCustom;
}