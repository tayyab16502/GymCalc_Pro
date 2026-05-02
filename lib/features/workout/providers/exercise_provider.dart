import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../../models/exercise_entity.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final selectedFilterProvider = StateProvider<String>((ref) => 'All');

final environmentFilterProvider = StateProvider<String>((ref) => 'All');

final exerciseListProvider = FutureProvider<List<ExerciseEntity>>((ref) async {
  final dbService = ref.watch(localDbProvider);
  final query = ref.watch(searchQueryProvider);
  final filter = ref.watch(selectedFilterProvider);
  final envFilter = ref.watch(environmentFilterProvider);

  List<ExerciseEntity> results = await dbService.searchExercises(query, filter);

  if (envFilter == 'Home') {
    results = results.where((e) =>
    e.equipment.toLowerCase() == 'body only' ||
        e.equipment.toLowerCase() == 'bodyweight'
    ).toList();
  } else if (envFilter == 'Gym') {
    results = results.where((e) =>
    e.equipment.toLowerCase() != 'body only' &&
        e.equipment.toLowerCase() != 'bodyweight'
    ).toList();
  }

  return results;
});

class SelectedExercisesNotifier extends StateNotifier<List<ExerciseEntity>> {
  SelectedExercisesNotifier() : super([]);

  void toggleExercise(ExerciseEntity exercise) {
    if (state.any((e) => e.exerciseId == exercise.exerciseId)) {
      state = state.where((e) => e.exerciseId != exercise.exerciseId).toList();
    } else {
      state = [...state, exercise];
    }
  }

  void clearSelection() {
    state = [];
  }
}

final selectedExercisesProvider = StateNotifierProvider<SelectedExercisesNotifier, List<ExerciseEntity>>((ref) {
  return SelectedExercisesNotifier();
});