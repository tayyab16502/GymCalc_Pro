import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/meal_log_entity.dart';
import '../../home/screens/home_screen.dart';

final dailyMealsProvider = FutureProvider.family<List<MealLogEntity>, DateTime>((ref, date) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getDailyMealLogs(date);
});

class DietScreen extends ConsumerStatefulWidget {
  const DietScreen({super.key});

  @override
  ConsumerState<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends ConsumerState<DietScreen> {
  DateTime _selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final mealsAsync = ref.watch(dailyMealsProvider(_selectedDate));

    int targetCalories = profileAsync.value?.tdee ?? 2100;
    int targetProtein = ((targetCalories * ((profileAsync.value?.proteinPercent ?? 30) / 100)) / 4).round();
    int targetCarbs = ((targetCalories * ((profileAsync.value?.carbsPercent ?? 40) / 100)) / 4).round();
    int targetFats = ((targetCalories * ((profileAsync.value?.fatsPercent ?? 30) / 100)) / 9).round();

    double consumedCalories = 0;
    double consumedProtein = 0;
    double consumedCarbs = 0;
    double consumedFats = 0;

    List<MealLogEntity> breakfast = [];
    List<MealLogEntity> lunch = [];
    List<MealLogEntity> dinner = [];
    List<MealLogEntity> snacks = [];

    if (mealsAsync.value != null) {
      for (var log in mealsAsync.value!) {
        consumedCalories += log.totalCalories;
        consumedProtein += log.totalProtein;
        consumedCarbs += log.totalCarbs;
        consumedFats += log.totalFat;

        if (log.mealType == 'Breakfast') breakfast.add(log);
        else if (log.mealType == 'Lunch') lunch.add(log);
        else if (log.mealType == 'Dinner') dinner.add(log);
        else snacks.add(log);
      }
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(
          backgroundColor: context.bg,
          elevation: 0,
          title: Text('Food & Nutrition Log', style: TextStyle(color: context.text, fontWeight: FontWeight.bold, fontSize: 20)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDateSelector(),
              const SizedBox(height: 12),
              _buildSummaryCard(
                targetCalories, consumedCalories,
                targetProtein, consumedProtein,
                targetCarbs, consumedCarbs,
                targetFats, consumedFats,
              ),
              const SizedBox(height: 24),
              _buildMealSection('Breakfast', breakfast, Icons.wb_sunny_rounded),
              _buildMealSection('Lunch', lunch, Icons.restaurant_menu_rounded),
              _buildMealSection('Dinner', dinner, Icons.nights_stay_rounded),
              _buildMealSection('Snacks', snacks, Icons.cookie_rounded),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios, color: context.primary, size: 18),
          onPressed: () {
            setState(() {
              _selectedDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day).subtract(const Duration(days: 1));
            });
          },
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Text(
          _selectedDate.day == DateTime.now().day && _selectedDate.month == DateTime.now().month && _selectedDate.year == DateTime.now().year
              ? 'Today'
              : '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
          style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: Icon(Icons.arrow_forward_ios, color: context.primary, size: 18),
          onPressed: () {
            setState(() {
              _selectedDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day).add(const Duration(days: 1));
            });
          },
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
      int tCal, double cCal,
      int tPro, double cPro,
      int tCarb, double cCarb,
      int tFat, double cFat
      ) {
    double calPercent = tCal > 0 ? (cCal / tCal).clamp(0.0, 1.0) : 0.0;
    int remaining = (tCal - cCal).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(cCal.round().toString(), style: TextStyle(color: context.text, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Eaten', style: TextStyle(color: context.textSecondary, fontSize: 11)),
                ],
              ),
              SizedBox(
                width: 75,
                height: 75,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 7,
                      color: context.bg,
                    ),
                    CircularProgressIndicator(
                      value: calPercent,
                      strokeWidth: 7,
                      backgroundColor: Colors.transparent,
                      color: context.primary,
                      strokeCap: StrokeCap.round,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(remaining >= 0 ? remaining.toString() : '0', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Left', style: TextStyle(color: context.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text('0', style: TextStyle(color: context.text, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Burned', style: TextStyle(color: context.textSecondary, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMacroLinear('Carbs', cCarb, tCarb, const Color(0xFF2196F3)),
              _buildMacroLinear('Protein', cPro, tPro, const Color(0xFF4CAF50)),
              _buildMacroLinear('Fat', cFat, tFat, const Color(0xFFFFC107)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroLinear(String title, double current, int total, Color color) {
    double percent = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: context.text, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 5,
                backgroundColor: context.bg,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 4),
            Text('${current.round()}/${total}g', style: TextStyle(color: context.textSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildMealSection(String title, List<MealLogEntity> meals, IconData icon) {
    double totalCalories = 0;
    for (var m in meals) {
      totalCalories += m.totalCalories;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: context.primary),
                  const SizedBox(width: 8),
                  Text(title, style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('${totalCalories.round()} kcal', style: TextStyle(color: context.text, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          if (meals.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 28.0, bottom: 8.0),
              child: Text('No foods logged yet.', style: TextStyle(color: context.textSecondary, fontSize: 13)),
            )
          else
            ...meals.map((m) {
              bool isLiquid = false;
              if (m.foodItem.value != null) {
                final cat = m.foodItem.value!.category.toLowerCase();
                final name = m.foodItem.value!.name.toLowerCase();
                isLiquid = cat.contains('beverage') || cat.contains('drink') || cat.contains('liquid') || name.contains('juice') || name.contains('milk') || name.contains('water') || name.contains('soda') || name.contains('cola');
              }
              String unit = isLiquid ? 'ml' : 'g';

              return Container(
                margin: const EdgeInsets.only(bottom: 6.0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.foodItem.value?.name ?? 'Unknown', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.text, fontSize: 14, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text('${(m.quantityMultiplier * 100).toStringAsFixed(0)} $unit', style: TextStyle(color: context.textSecondary, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${m.totalCalories.round()} kcal', style: TextStyle(color: context.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            }).toList(),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: TextButton.icon(
              onPressed: () => context.push('/add-food/$title'),
              icon: Icon(Icons.add_circle_outline, color: context.primary, size: 18),
              label: Text('ADD FOOD', style: TextStyle(color: context.primary, fontWeight: FontWeight.bold, fontSize: 12)),
              style: TextButton.styleFrom(
                backgroundColor: context.primary.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}