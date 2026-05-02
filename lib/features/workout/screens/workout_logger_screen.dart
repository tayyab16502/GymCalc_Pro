import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smart_exercise_image.dart';
import '../providers/exercise_provider.dart';
import '../../../../models/exercise_entity.dart';
import '../../../../main.dart';

class WorkoutLoggerScreen extends ConsumerStatefulWidget {
  const WorkoutLoggerScreen({super.key});

  @override
  ConsumerState<WorkoutLoggerScreen> createState() => _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends ConsumerState<WorkoutLoggerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = ['All', 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Abdominals'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref.read(searchQueryProvider.notifier).state = _searchController.text;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _applyTemplate(String title, List<String> targetMuscles) async {
    final dbService = ref.read(localDbProvider);
    final allExercises = await dbService.searchExercises('', 'All');
    final selectedEnv = ref.read(environmentFilterProvider);

    List<ExerciseEntity> filtered = allExercises.where((e) {
      bool matchesEnv = true;
      if (selectedEnv == 'Home') {
        matchesEnv = e.equipment.toLowerCase() == 'body only' || e.equipment.toLowerCase() == 'bodyweight';
      } else if (selectedEnv == 'Gym') {
        matchesEnv = e.equipment.toLowerCase() != 'body only' && e.equipment.toLowerCase() != 'bodyweight';
      }
      bool matchesMuscle = targetMuscles.contains(e.bodyPart.toLowerCase()) || targetMuscles.contains(e.targetMuscle.toLowerCase());
      return matchesEnv && matchesMuscle;
    }).toList();

    List<ExerciseEntity> templateExercises = [];
    for (String muscle in targetMuscles) {
      var muscleExercises = filtered.where((e) => e.bodyPart.toLowerCase() == muscle || e.targetMuscle.toLowerCase() == muscle).toList();
      muscleExercises.shuffle();
      if (muscleExercises.isNotEmpty) {
        templateExercises.add(muscleExercises.first);
      }
      if (muscleExercises.length > 1 && templateExercises.length < 6) {
        templateExercises.add(muscleExercises[1]);
      }
    }

    ref.read(selectedExercisesProvider.notifier).clearSelection();
    for (var ex in templateExercises.take(6)) {
      ref.read(selectedExercisesProvider.notifier).toggleExercise(ex);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$title template applied!'), backgroundColor: context.primary),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedExercises = ref.watch(selectedExercisesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(
          backgroundColor: context.bg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: context.text),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Workout Logger',
            style: TextStyle(color: context.text, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.history, color: context.primary),
              onPressed: () {
                context.push('/history');
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: context.primary,
            labelColor: context.primary,
            unselectedLabelColor: context.textSecondary,
            tabs: const [
              Tab(text: 'Library'),
              Tab(text: 'Templates'),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  _buildLibraryTab(),
                  _buildTemplatesTab(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: selectedExercises.isEmpty ? null : () {
                    context.push('/active-workout');
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 28),
                  label: Text(
                    selectedExercises.isEmpty
                        ? 'Select Exercises'
                        : 'Start Session (${selectedExercises.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: context.surface,
                    disabledForegroundColor: context.textSecondary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryTab() {
    final selectedFilter = ref.watch(selectedFilterProvider);
    final selectedEnv = ref.watch(environmentFilterProvider);
    final exercisesAsyncValue = ref.watch(exerciseListProvider);
    final selectedExercises = ref.watch(selectedExercisesProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                _buildEnvToggle(context, 'All', Icons.fitness_center, selectedEnv),
                _buildEnvToggle(context, 'Home', Icons.home_filled, selectedEnv),
                _buildEnvToggle(context, 'Gym', Icons.sports_gymnastics, selectedEnv),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: context.text),
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                hintStyle: TextStyle(color: context.textSecondary),
                prefixIcon: Icon(Icons.search, color: context.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear, color: context.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filters.length,
            itemBuilder: (context, index) {
              final isSelected = selectedFilter == _filters[index];
              return GestureDetector(
                onTap: () {
                  ref.read(selectedFilterProvider.notifier).state = _filters[index];
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? context.primary : context.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      _filters[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : context.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: exercisesAsyncValue.when(
            data: (exercises) {
              if (exercises.isEmpty) return Center(child: Text('No exercises found.', style: TextStyle(color: context.textSecondary, fontSize: 16)));
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  final isSelected = selectedExercises.any((e) => e.exerciseId == exercise.exerciseId);
                  return _buildExerciseCard(
                    exercise: exercise,
                    isSelected: isSelected,
                    onToggle: () => ref.read(selectedExercisesProvider.notifier).toggleExercise(exercise),
                  );
                },
              );
            },
            loading: () => Center(child: CircularProgressIndicator(color: context.primary)),
            error: (error, stack) => const Center(child: Text('Error loading data', style: TextStyle(color: Colors.redAccent))),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplatesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTemplateCard('Push Day (PPL)', 'Chest, Shoulders & Triceps focus.', ['chest', 'shoulders', 'triceps']),
        _buildTemplateCard('Pull Day (PPL)', 'Back, Lats & Biceps focus.', ['lower back', 'middle back', 'lats', 'traps', 'biceps']),
        _buildTemplateCard('Leg Day (PPL)', 'Quads, Hamstrings & Calves focus.', ['quadriceps', 'hamstrings', 'calves', 'glutes']),
        _buildTemplateCard('Full Body 5x5', 'Compound movements for full body.', ['chest', 'lats', 'quadriceps', 'shoulders', 'lower back']),
        _buildTemplateCard('Core & Cardio', 'Abdominals and fat burn focus.', ['abdominals', 'cardio']),
      ],
    );
  }

  Widget _buildTemplateCard(String title, String desc, List<String> muscles) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(desc, style: TextStyle(color: context.textSecondary, fontSize: 14)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _applyTemplate(title, muscles),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.primary.withOpacity(0.2),
                foregroundColor: context.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Load Template', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEnvToggle(BuildContext context, String title, IconData icon, String selectedEnv) {
    bool isSelected = selectedEnv == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(environmentFilterProvider.notifier).state = title;
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? context.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : context.textSecondary),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(color: isSelected ? Colors.white : context.textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseCard({required ExerciseEntity exercise, required bool isSelected, required VoidCallback onToggle}) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? context.primary.withOpacity(0.1) : context.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? context.primary : Colors.transparent, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(12)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: exercise.gifUrl.isNotEmpty
                    ? SmartExerciseImage(
                  imageName: exercise.gifUrl,
                  fit: BoxFit.cover,
                )
                    : Icon(Icons.fitness_center, color: context.textSecondary),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.text, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(exercise.bodyPart.toUpperCase(), style: TextStyle(color: context.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 8.0), child: Text('•', style: TextStyle(color: context.textSecondary))),
                      Expanded(child: Text(exercise.equipment, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.textSecondary, fontSize: 13))),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 16),
                    const SizedBox(width: 4),
                    Text('${exercise.metValue} MET', style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: Icon(isSelected ? Icons.check_circle : Icons.add_circle_outline, color: isSelected ? context.primary : context.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onToggle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}