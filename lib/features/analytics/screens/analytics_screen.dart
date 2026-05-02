import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/workout_history_entity.dart';
import '../../../../models/meal_log_entity.dart';

final analyticsHistoryProvider = FutureProvider<List<WorkoutHistoryEntity>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getAllWorkoutHistory();
});

final analyticsMealsProvider = FutureProvider<List<MealLogEntity>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getAllMealLogs();
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(analyticsHistoryProvider);
    final mealsAsync = ref.watch(analyticsMealsProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        title: Text('Analytics & Progress', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: historyAsync.when(
        data: (workouts) {
          return mealsAsync.when(
            data: (meals) {
              if (workouts.isEmpty && meals.isEmpty) {
                return Center(
                  child: Text('No data available. Log workouts or meals!', style: TextStyle(color: context.textSecondary, fontSize: 16)),
                );
              }

              List<DateTime> last7Days = List.generate(7, (index) {
                final d = DateTime.now().subtract(Duration(days: 6 - index));
                return DateTime(d.year, d.month, d.day);
              });

              List<double> caloriesIn = List.filled(7, 0.0);
              List<double> caloriesOut = List.filled(7, 0.0);
              List<double> volume = List.filled(7, 0.0);
              double totalProtein = 0;
              double totalCarbs = 0;
              double totalFats = 0;

              for (var m in meals) {
                DateTime md = DateTime(m.date.year, m.date.month, m.date.day);
                int index = last7Days.indexOf(md);
                if (index != -1) {
                  caloriesIn[index] += m.totalCalories;
                  totalProtein += m.totalProtein;
                  totalCarbs += m.totalCarbs;
                  totalFats += m.totalFat;
                }
              }

              for (var w in workouts) {
                DateTime wd = DateTime(w.date.year, w.date.month, w.date.day);
                int index = last7Days.indexOf(wd);
                if (index != -1) {
                  caloriesOut[index] += w.caloriesBurned;
                  volume[index] += w.totalVolume;
                }
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calorie Trend (Last 7 Days)', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(width: 12, height: 12, color: const Color(0xFF2196F3)),
                        const SizedBox(width: 4),
                        Text('Intake', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                        const SizedBox(width: 16),
                        Container(width: 12, height: 12, color: Colors.orangeAccent),
                        const SizedBox(width: 4),
                        Text('Burned', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCaloriesLineChart(context, last7Days, caloriesIn, caloriesOut),
                    const SizedBox(height: 40),
                    Text('Macros Breakdown (Last 7 Days)', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildMacrosPieChart(context, totalProtein, totalCarbs, totalFats),
                    const SizedBox(height: 40),
                    Text('Workout Volume (Last 7 Days)', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildVolumeBarChart(context, last7Days, volume),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
            loading: () => Center(child: CircularProgressIndicator(color: context.primary)),
            error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: context.primary)),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
      ),
    );
  }

  Widget _buildCaloriesLineChart(BuildContext context, List<DateTime> days, List<double> calIn, List<double> calOut) {
    double maxCal = 100;
    for (var c in calIn) if (c > maxCal) maxCal = c;
    for (var c in calOut) if (c > maxCal) maxCal = c;

    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
      child: LineChart(
        LineChartData(
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (spot) => context.primary,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  return LineTooltipItem(
                    '${spot.y.round()} kcal',
                    TextStyle(color: context.white, fontWeight: FontWeight.bold),
                  );
                }).toList();
              },
            ),
          ),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _getDayName(days[value.toInt()].weekday),
                        style: TextStyle(color: context.textSecondary, fontSize: 12),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: maxCal * 1.2,
          lineBarsData: [
            LineChartBarData(
              spots: calIn.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              color: const Color(0xFF2196F3),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(radius: 4, color: const Color(0xFF2196F3), strokeWidth: 2, strokeColor: context.surface),
              ),
            ),
            LineChartBarData(
              spots: calOut.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              color: Colors.orangeAccent,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(radius: 4, color: Colors.orangeAccent, strokeWidth: 2, strokeColor: context.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacrosPieChart(BuildContext context, double protein, double carbs, double fats) {
    double total = protein + carbs + fats;
    if (total == 0) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
        child: Center(child: Text('No macros logged.', style: TextStyle(color: context.textSecondary))),
      );
    }

    double pPct = (protein / total) * 100;
    double cPct = (carbs / total) * 100;
    double fPct = (fats / total) * 100;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          SizedBox(
            height: 150,
            width: 150,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(color: const Color(0xFF4CAF50), value: protein, title: '${pPct.round()}%', radius: 30, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: const Color(0xFF2196F3), value: carbs, title: '${cPct.round()}%', radius: 30, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: const Color(0xFFFFC107), value: fats, title: '${fPct.round()}%', radius: 30, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMacroLegend(context, 'Protein', const Color(0xFF4CAF50), protein),
                const SizedBox(height: 12),
                _buildMacroLegend(context, 'Carbs', const Color(0xFF2196F3), carbs),
                const SizedBox(height: 12),
                _buildMacroLegend(context, 'Fat', const Color(0xFFFFC107), fats),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroLegend(BuildContext context, String title, Color color, double amount) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(color: context.textSecondary, fontSize: 14)),
        const Spacer(),
        Text('${amount.round()}g', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildVolumeBarChart(BuildContext context, List<DateTime> days, List<double> volume) {
    double maxVol = 100;
    for (var v in volume) if (v > maxVol) maxVol = v;

    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVol * 1.2,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => context.primary,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem('${rod.toY.round()} kg', TextStyle(color: context.white, fontWeight: FontWeight.bold));
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(_getDayName(days[value.toInt()].weekday), style: TextStyle(color: context.textSecondary, fontSize: 12)),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: volume.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value,
                  color: context.primary,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                  backDrawRodData: BackgroundBarChartRodData(show: true, toY: maxVol * 1.2, color: context.bg),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}