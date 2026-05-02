import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/theme/app_theme.dart';
import '../../../../main.dart';
import '../../../../models/workout_history_entity.dart';

final workoutHistoryProvider = FutureProvider<List<WorkoutHistoryEntity>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  return await dbService.getAllWorkoutHistory();
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  Future<void> _generateAndSavePdf(BuildContext context, WorkoutHistoryEntity workout) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('GymCalc Pro - Session Log', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Date: ${workout.date.toString().split('.')[0]}'),
              pw.Text('Duration: ${(workout.durationInSeconds / 60).toStringAsFixed(0)} minutes'),
              pw.Text('Calories Burned: ${workout.caloriesBurned.toStringAsFixed(0)} kcal'),
              pw.SizedBox(height: 20),
              pw.Text('Workout Summary:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Total Sets', 'Total Volume Lifted (kg)'],
                  <String>[workout.totalSets.toString(), workout.totalVolume.toStringAsFixed(1)],
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Text('Exported via GymCalc Pro App', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
            ],
          );
        },
      ),
    );

    try {
      Directory? baseDir;

      if (Platform.isAndroid) {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          await Permission.storage.request();
        }
        var manageStatus = await Permission.manageExternalStorage.status;
        if (!manageStatus.isGranted) {
          await Permission.manageExternalStorage.request();
        }

        baseDir = Directory('/storage/emulated/0/Download');
        if (!await baseDir.exists()) {
          baseDir = Directory('/storage/emulated/0/Downloads');
        }
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }

      final fileName = 'Workout_Log_${workout.date.millisecondsSinceEpoch}.pdf';
      String filePath = '${baseDir?.path}/$fileName';
      File file = File(filePath);

      try {
        await file.writeAsBytes(await pdf.save());
      } catch (e) {
        baseDir = await getExternalStorageDirectory();
        filePath = '${baseDir?.path}/$fileName';
        file = File(filePath);

        try {
          await file.writeAsBytes(await pdf.save());
        } catch (e2) {
          baseDir = await getApplicationDocumentsDirectory();
          filePath = '${baseDir.path}/$fileName';
          file = File(filePath);
          await file.writeAsBytes(await pdf.save());
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved successfully at:\n$filePath', style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save PDF: $e', style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  String _formatDateGroup(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate == today) {
      return 'Today';
    } else if (targetDate == yesterday) {
      return 'Yesterday';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(workoutHistoryProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.text),
          onPressed: () => context.pop(),
        ),
        title: Text('Workout History', style: TextStyle(color: context.text, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: historyAsync.when(
        data: (workouts) {
          if (workouts.isEmpty) {
            return Center(
              child: Text('No completed workouts yet.', style: TextStyle(color: context.textSecondary, fontSize: 16)),
            );
          }

          Map<String, List<WorkoutHistoryEntity>> groupedWorkouts = {};
          for (var w in workouts) {
            final group = _formatDateGroup(w.date);
            if (!groupedWorkouts.containsKey(group)) {
              groupedWorkouts[group] = [];
            }
            groupedWorkouts[group]!.add(w);
          }

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              for (var group in groupedWorkouts.keys) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 8),
                  child: Text(group, style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                ...groupedWorkouts[group]!.map((workout) => _buildWorkoutCard(context, workout)).toList(),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: context.primary)),
        error: (err, stack) => Center(child: Text('Error loading history: $err', style: const TextStyle(color: Colors.redAccent))),
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, WorkoutHistoryEntity workout) {
    final minutes = (workout.durationInSeconds / 60).floor();
    final dateStr = '${workout.date.day}/${workout.date.month}/${workout.date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Session on $dateStr', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                onPressed: () => _generateAndSavePdf(context, workout),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.timer, color: context.textSecondary, size: 16),
              const SizedBox(width: 4),
              Text('$minutes mins', style: TextStyle(color: context.textSecondary)),
              const SizedBox(width: 16),
              const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 16),
              const SizedBox(width: 4),
              Text('${workout.caloriesBurned.toStringAsFixed(0)} kcal', style: TextStyle(color: context.textSecondary)),
              const SizedBox(width: 16),
              Icon(Icons.fitness_center, color: context.primary, size: 16),
              const SizedBox(width: 4),
              Text('${workout.totalVolume} kg', style: TextStyle(color: context.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}