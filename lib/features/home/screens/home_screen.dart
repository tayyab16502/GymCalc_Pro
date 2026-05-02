import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../profile/screens/profile_screen.dart';
import '../../notifications/screens/notification_screen.dart';
import '../../analytics/screens/analytics_screen.dart';
import '../../diet/screens/diet_screen.dart';
import '../../../../models/user_profile_entity.dart';
import '../../../../models/meal_log_entity.dart';
import '../../../core/widgets/custom_nav_bar.dart';

final todayFoodCaloriesProvider = FutureProvider<double>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getTodayCaloriesConsumed();
});

final todayBurnedCaloriesProvider = FutureProvider<double>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getTodayCaloriesBurned();
});

final todayMacrosProvider = FutureProvider<Map<String, double>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getTodayMacros();
});

final userProfileProvider = FutureProvider<UserProfileEntity?>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getUserProfile();
});

final streakProvider = FutureProvider<int>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getUserStreak();
});

final todayHomeMealsProvider = FutureProvider<List<MealLogEntity>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getDailyMealLogs(DateTime.now());
});

final todayWaterProvider = FutureProvider<int>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getTodayWaterIntake();
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getUnreadNotificationCount();
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  String _getFormattedDate() {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  Future<void> _onRefresh() async {
    ref.invalidate(userProfileProvider);
    ref.invalidate(todayFoodCaloriesProvider);
    ref.invalidate(todayBurnedCaloriesProvider);
    ref.invalidate(todayMacrosProvider);
    ref.invalidate(todayHomeMealsProvider);
    ref.invalidate(streakProvider);
    ref.invalidate(todayWaterProvider);

    await Future.wait([
      ref.read(userProfileProvider.future),
      ref.read(todayFoodCaloriesProvider.future),
      ref.read(todayBurnedCaloriesProvider.future),
      ref.read(todayMacrosProvider.future),
      ref.read(todayHomeMealsProvider.future),
      ref.read(streakProvider.future),
      ref.read(todayWaterProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          RefreshIndicator(
            onRefresh: _onRefresh,
            color: context.primary,
            backgroundColor: context.surface,
            edgeOffset: 20,
            child: _buildDashboard(),
          ),
          const DietScreen(),
          const AnalyticsScreen(),
          const NotificationScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: CustomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 0) {
            _onRefresh();
          }
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildDashboard() {
    final foodCalAsync = ref.watch(todayFoodCaloriesProvider);
    final burnCalAsync = ref.watch(todayBurnedCaloriesProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final streakAsync = ref.watch(streakProvider);
    final macrosAsync = ref.watch(todayMacrosProvider);
    final mealsAsync = ref.watch(todayHomeMealsProvider);
    final waterAsync = ref.watch(todayWaterProvider);

    bool isProfileLoading = profileAsync.isLoading && profileAsync.value == null;

    String userName = profileAsync.value?.name ?? 'User';
    int tdee = profileAsync.value?.tdee ?? 2100;
    int streak = streakAsync.value ?? 0;

    double consumedCal = foodCalAsync.value ?? 0.0;
    double burnedCal = burnCalAsync.value ?? 0.0;

    int targetProtein = ((tdee * (profileAsync.value?.proteinPercent ?? 30) / 100) / 4).round();
    int targetCarbs = ((tdee * (profileAsync.value?.carbsPercent ?? 40) / 100) / 4).round();
    int targetFats = ((tdee * (profileAsync.value?.fatsPercent ?? 30) / 100) / 9).round();

    double currentProtein = macrosAsync.value?['protein'] ?? 0.0;
    double currentCarbs = macrosAsync.value?['carbs'] ?? 0.0;
    double currentFats = macrosAsync.value?['fat'] ?? 0.0;

    int waterMl = waterAsync.value ?? 0;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 90.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_getFormattedDate(), style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      isProfileLoading
                          ? Container(height: 28, width: 140, decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(8)))
                          : Text('Hello, $userName!', style: TextStyle(color: context.text, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: context.primary.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_fire_department_rounded, color: context.primary, size: 18),
                      const SizedBox(width: 6),
                      Text('$streak Days', style: TextStyle(color: context.text, fontWeight: FontWeight.w700, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Center(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: tdee > 0 ? (consumedCal / tdee).clamp(0.0, 1.0) : 0.0,
                        strokeWidth: 12,
                        backgroundColor: context.bg,
                        color: context.primary,
                        strokeCap: StrokeCap.round,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_rounded, color: context.textSecondary, size: 20),
                          const SizedBox(height: 4),
                          Text(consumedCal.toStringAsFixed(0), style: TextStyle(color: context.text, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1.0)),
                          const SizedBox(height: 2),
                          isProfileLoading
                              ? Container(height: 14, width: 60, decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(4)))
                              : Text('of $tdee kcal', style: TextStyle(color: context.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildMacroBar('Protein', currentProtein.round(), targetProtein, const Color(0xFF4CAF50))),
                  const SizedBox(width: 12),
                  Expanded(child: _buildMacroBar('Carbs', currentCarbs.round(), targetCarbs, const Color(0xFF2196F3))),
                  const SizedBox(width: 12),
                  Expanded(child: _buildMacroBar('Fat', currentFats.round(), targetFats, const Color(0xFFFFC107))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () { setState(() { _currentIndex = 1; }); },
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Add Meal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      shadowColor: context.primary.withOpacity(0.3),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/workout-logger'),
                    icon: const Icon(Icons.fitness_center_rounded, size: 20),
                    label: const Text('Log Workout', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.surface,
                      foregroundColor: context.text,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: context.bg, width: 2)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: context.surface,
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [context.surface, const Color(0xFF2196F3).withOpacity(0.1)],
                        )
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: const Color(0xFF2196F3).withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.water_drop_rounded, color: Color(0xFF2196F3), size: 20),
                            ),
                            InkWell(
                              onTap: () async {
                                final db = ref.read(localDbProvider);
                                await db.addWaterIntake(250);
                                ref.refresh(todayWaterProvider);
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: Color(0xFF2196F3), shape: BoxShape.circle),
                                child: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Water', style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('${(waterMl / 1000).toStringAsFixed(1)}L / 3.0L', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: context.surface,
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [context.surface, context.primary.withOpacity(0.1)],
                        )
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: context.primary.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.local_fire_department_rounded, color: context.primary, size: 20),
                        ),
                        const SizedBox(height: 16),
                        Text('Gym Burn', style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('${burnedCal.toStringAsFixed(0)} kcal', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Recent Meals', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            const SizedBox(height: 16),
            if (mealsAsync.value == null || mealsAsync.value!.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(color: context.surface.withOpacity(0.5), borderRadius: BorderRadius.circular(16), border: Border.all(color: context.surface)),
                child: Column(
                  children: [
                    Icon(Icons.restaurant_rounded, color: context.textSecondary, size: 32),
                    const SizedBox(height: 8),
                    Text('No meals logged today yet', style: TextStyle(color: context.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              )
            else
              ...mealsAsync.value!.take(3).map((m) {
                IconData icon = Icons.restaurant_rounded;
                if (m.mealType == 'Breakfast') icon = Icons.wb_twilight_rounded;
                if (m.mealType == 'Lunch') icon = Icons.wb_sunny_rounded;
                if (m.mealType == 'Dinner') icon = Icons.nights_stay_rounded;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: _buildMealCard(m.foodItem.value?.name ?? m.mealType, '${m.totalCalories.round()} kcal', icon),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroBar(String title, int current, int total, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            Text('${current}g', style: TextStyle(color: context.text, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
              value: total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0,
              minHeight: 5,
              backgroundColor: context.bg,
              valueColor: AlwaysStoppedAnimation<Color>(color)
          ),
        ),
        const SizedBox(height: 4),
        Text('of ${total}g', style: TextStyle(color: context.textSecondary, fontSize: 10)),
      ],
    );
  }

  Widget _buildMealCard(String title, String calories, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.bg, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: context.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.text, fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Logged today', style: TextStyle(color: context.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: context.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Text(calories, style: TextStyle(color: context.primary, fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}