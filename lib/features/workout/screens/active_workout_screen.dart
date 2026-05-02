import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vibration/vibration.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smart_exercise_image.dart';
import '../../../core/services/notification_service.dart';
import '../providers/exercise_provider.dart';
import '../../../../main.dart';
import '../../../../models/workout_history_entity.dart';
import '../../../../models/user_profile_entity.dart';
import '../../home/screens/home_screen.dart';
import '../../analytics/screens/analytics_screen.dart';

class SetData {
  String weight;
  String reps;
  bool isDropSet;

  SetData({this.weight = '-', this.reps = '', this.isDropSet = false});
}

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  int _currentIndex = 0;
  int _currentSetIndex = 0;
  bool _isResting = false;
  bool _isSuperset = false;

  int _workoutSeconds = 0;
  int _restSeconds = 0;

  Timer? _workoutTimer;
  Timer? _restTimer;
  Timer? _imageTimer;
  bool _showFrame2 = false;

  List<SetData> _currentSets = [];

  double _totalSessionVolume = 0.0;
  int _totalSessionSets = 0;

  double _currentExerciseMaxWeight = 0.0;
  double _historicalMaxWeight = 0.0;

  UserProfileEntity? _userProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _startWorkoutTimer();

    _imageTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && !_isResting) {
        setState(() {
          _showFrame2 = !_showFrame2;
        });
      }
    });
  }

  Future<void> _fetchUserProfile() async {
    final dbService = ref.read(localDbProvider);
    final profile = await dbService.getUserProfile();
    setState(() {
      _userProfile = profile;
    });
    await _generateSmartSetsForCurrentExercise();
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _workoutSeconds++;
        });
      }
    });
  }

  int _calculateLive1RM() {
    if (_currentSets.isEmpty) return 0;
    final currentSet = _currentSets[_currentSetIndex];
    double w = double.tryParse(currentSet.weight) ?? 0;
    int r = int.tryParse(currentSet.reps) ?? 0;
    if (w == 0 || r == 0) return 0;
    return (w * (1 + (r / 30.0))).round();
  }

  String _calculateDynamicWeight(String equipment, String level) {
    if (equipment == 'body only' || equipment == 'bodyweight') return 'Body';
    if (equipment == 'dumbbell' || equipment == 'kettlebell') {
      if (level == 'beginner') return '5';
      if (level == 'intermediate') return '10';
      return '15';
    }
    if (equipment == 'barbell') {
      if (level == 'beginner') return '20';
      if (level == 'intermediate') return '40';
      return '60';
    }
    if (equipment == 'cable') {
      if (level == 'beginner') return '15';
      if (level == 'intermediate') return '25';
      return '35';
    }
    if (level == 'beginner') return '10';
    if (level == 'intermediate') return '20';
    return '30';
  }

  Future<void> _generateSmartSetsForCurrentExercise() async {
    final exercises = ref.read(selectedExercisesProvider);
    if (exercises.isEmpty || _currentIndex >= exercises.length || _userProfile == null) return;

    final currentExercise = exercises[_currentIndex];
    List<String> repScheme = [];

    _currentExerciseMaxWeight = 0.0;
    final dbService = ref.read(localDbProvider);
    final progress = await dbService.getExerciseProgress(currentExercise.exerciseId);
    _historicalMaxWeight = progress?.lastWeightLifted ?? 0.0;

    String suggestedWeight = _calculateDynamicWeight(currentExercise.equipment, _userProfile!.fitnessLevel);

    if (progress != null && currentExercise.equipment != 'body only' && currentExercise.equipment != 'bodyweight') {
      if (progress.sessionsAtCurrentWeight >= 3) {
        suggestedWeight = (progress.lastWeightLifted + 2.5).toString();
      } else {
        suggestedWeight = progress.lastWeightLifted.toString();
      }
    }

    final bodyPart = currentExercise.bodyPart.toLowerCase();
    bool isEnduranceMuscle = bodyPart == 'abdominals' || bodyPart == 'calves';

    if (isEnduranceMuscle) {
      if (_userProfile!.fitnessLevel == 'beginner') { repScheme = ['20', '15', '12']; }
      else if (_userProfile!.fitnessLevel == 'intermediate') { repScheme = ['25', '20', '15', '15']; }
      else { repScheme = ['30', '25', '20', '15', '15']; }
    } else {
      if (_userProfile!.fitnessLevel == 'beginner') { repScheme = ['12', '10', '8']; }
      else if (_userProfile!.fitnessLevel == 'intermediate') { repScheme = ['15', '12', '10', '8']; }
      else { repScheme = ['15', '12', '10', '8', '6']; }
    }

    if (mounted) {
      setState(() {
        _currentSetIndex = 0;
        _currentSets = List.generate(repScheme.length, (index) {
          return SetData(reps: repScheme[index], weight: suggestedWeight);
        });
      });
    }
  }

  void _saveCurrentExerciseProgress() {
    final exercises = ref.read(selectedExercisesProvider);
    if (exercises.isEmpty || _currentIndex >= exercises.length) return;
    if (_currentExerciseMaxWeight > 0) {
      final equipment = exercises[_currentIndex].equipment.toLowerCase();
      if (equipment != 'body only' && equipment != 'bodyweight') {
        final dbService = ref.read(localDbProvider);
        dbService.saveExerciseWeight(exercises[_currentIndex].exerciseId, _currentExerciseMaxWeight);
      }
    }
  }

  void _completeSet() {
    final currentSet = _currentSets[_currentSetIndex];
    double weight = double.tryParse(currentSet.weight) ?? 0;
    int reps = int.tryParse(currentSet.reps) ?? 0;

    _totalSessionVolume += (weight * reps);
    _totalSessionSets++;

    if (weight > _currentExerciseMaxWeight) {
      _currentExerciseMaxWeight = weight;
    }

    if (weight > _historicalMaxWeight && weight > 0 && currentSet.weight != 'Body') {
      _historicalMaxWeight = weight;

      final exercises = ref.read(selectedExercisesProvider);
      final exerciseName = exercises.isNotEmpty && _currentIndex < exercises.length ? exercises[_currentIndex].name : 'Exercise';

      ref.read(notificationServiceProvider).triggerAndSaveNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: 'New Personal Record! 🏆',
        body: 'You just lifted $weight kg on $exerciseName. Incredible progress!',
        icon: Icons.emoji_events,
        color: Colors.amber,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber),
                const SizedBox(width: 8),
                Text('New All-Time PR: $weight kg! 🏆', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            backgroundColor: context.surface,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    final exercises = ref.read(selectedExercisesProvider);
    bool isLastSet = _currentSetIndex == _currentSets.length - 1;
    bool isLastExercise = _currentIndex == exercises.length - 1;

    if (isLastSet && isLastExercise) {
      _saveCurrentExerciseProgress();
      _finishWorkout();
    } else if (isLastSet && !isLastExercise) {
      if (_isSuperset) {
        _saveCurrentExerciseProgress();
        setState(() {
          _currentIndex++;
          _isSuperset = false;
        });
        _generateSmartSetsForCurrentExercise();
      } else {
        _startRestTimer();
      }
    } else {
      if (currentSet.isDropSet) {
        _skipRest();
      } else {
        _startRestTimer();
      }
    }
  }

  void _startRestTimer() async {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 200);
    }

    setState(() {
      _isResting = true;
      _restSeconds = 60;
    });

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (mounted) {
        if (_restSeconds > 0) {
          setState(() { _restSeconds--; });
        } else {
          if (hasVibrator == true) {
            Vibration.vibrate(pattern: [0, 500, 200, 500]);
          }
          _skipRest();
        }
      }
    });
  }

  void _skipRest() async {
    _restTimer?.cancel();
    final exercises = ref.read(selectedExercisesProvider);
    if (_currentIndex >= exercises.length) return;

    if (_currentSetIndex < _currentSets.length - 1) {
      setState(() {
        _isResting = false;
        _currentSetIndex++;
      });
    } else {
      _saveCurrentExerciseProgress();
      setState(() {
        _isResting = false;
        _currentIndex++;
      });
      if (_currentIndex < exercises.length) {
        await _generateSmartSetsForCurrentExercise();
      } else {
        _finishWorkout();
      }
    }
  }

  Future<void> _finishWorkout() async {
    _workoutTimer?.cancel();

    final exercises = ref.read(selectedExercisesProvider);
    if (exercises.isNotEmpty && _userProfile != null) {
      double avgMet = exercises.map((e) => e.metValue).reduce((a, b) => a + b) / exercises.length;
      double userWeightKg = _userProfile!.weightKg;
      double timeInHours = _workoutSeconds / 3600.0;

      double caloriesBurned = avgMet * userWeightKg * timeInHours;

      final history = WorkoutHistoryEntity()
        ..date = DateTime.now()
        ..durationInSeconds = _workoutSeconds
        ..totalVolume = _totalSessionVolume
        ..caloriesBurned = caloriesBurned
        ..totalSets = _totalSessionSets;

      final dbService = ref.read(localDbProvider);
      await dbService.saveWorkoutHistory(history);
    }

    ref.read(selectedExercisesProvider.notifier).clearSelection();

    ref.refresh(todayBurnedCaloriesProvider);
    ref.refresh(streakProvider);
    ref.refresh(analyticsHistoryProvider);

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    _restTimer?.cancel();
    _imageTimer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = (seconds / 60).floor().toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_userProfile == null) {
      return Scaffold(backgroundColor: context.bg, body: Center(child: CircularProgressIndicator(color: context.primary)));
    }

    final exercises = ref.watch(selectedExercisesProvider);

    if (exercises.isEmpty) {
      return Scaffold(backgroundColor: context.bg, appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0), body: Center(child: Text('No exercises selected', style: TextStyle(color: context.text))));
    }

    if (_isResting) {
      return _buildRestScreen();
    }

    final exercise = exercises[_currentIndex];
    String imagePath = exercise.gifUrl;
    if (imagePath.contains('0.jpg') && _showFrame2) {
      imagePath = imagePath.replaceAll('0.jpg', '1.jpg');
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.text),
          onPressed: () {
            ref.read(selectedExercisesProvider.notifier).clearSelection();
            context.pop();
          },
        ),
        title: Column(
          children: [
            Text('Exercise ${_currentIndex + 1} of ${exercises.length}', style: TextStyle(color: context.textSecondary, fontSize: 16)),
            Text(_formatTime(_workoutSeconds), style: TextStyle(color: context.primary, fontSize: 14)),
          ],
        ),
        centerTitle: true,
        actions: [
          TextButton(onPressed: _finishWorkout, child: Text('FINISH', style: TextStyle(color: context.primary, fontWeight: FontWeight.bold))),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / exercises.length,
            backgroundColor: context.surface,
            valueColor: AlwaysStoppedAnimation<Color>(context.primary),
            minHeight: 4,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: imagePath.isNotEmpty
                          ? SmartExerciseImage(
                        key: ValueKey(imagePath),
                        imageName: imagePath,
                        fit: BoxFit.contain,
                      )
                          : Icon(Icons.fitness_center, size: 60, color: context.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(exercise.name, style: TextStyle(color: context.text, fontSize: 24, fontWeight: FontWeight.bold))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber)),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text('1RM: ${_calculateLive1RM()} kg', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: context.primary.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                        child: Text(exercise.bodyPart.toUpperCase(), style: TextStyle(color: context.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(20)),
                        child: Text(exercise.equipment, style: TextStyle(color: context.textSecondary, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('Instructions', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ...exercise.instructions.map((inst) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: TextStyle(color: context.primary, fontSize: 18, fontWeight: FontWeight.bold)),
                        Expanded(child: Text(inst, style: TextStyle(color: context.textSecondary, height: 1.5))),
                      ],
                    ),
                  )),
                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Smart Sets', style: TextStyle(color: context.text, fontSize: 18, fontWeight: FontWeight.bold)),
                      if (_currentIndex < exercises.length - 1)
                        GestureDetector(
                          onTap: () => setState(() => _isSuperset = !_isSuperset),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _isSuperset ? context.primary.withOpacity(0.2) : Colors.transparent,
                              border: Border.all(color: _isSuperset ? context.primary : context.textSecondary),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.link, color: _isSuperset ? context.primary : context.textSecondary, size: 16),
                                const SizedBox(width: 6),
                                Text('Superset with Next', style: TextStyle(color: _isSuperset ? context.primary : context.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(width: 40, child: Text('SET', style: TextStyle(color: context.textSecondary, fontSize: 12))),
                            Expanded(child: Center(child: Text('KG', style: TextStyle(color: context.textSecondary, fontSize: 12)))),
                            Expanded(child: Center(child: Text('REPS', style: TextStyle(color: context.textSecondary, fontSize: 12)))),
                            const SizedBox(width: 32),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._currentSets.asMap().entries.map((entry) {
                          int index = entry.key;
                          SetData setData = entry.value;
                          bool isActive = index == _currentSetIndex;
                          bool isDone = index < _currentSetIndex;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                            decoration: BoxDecoration(
                              color: isActive ? context.primary.withOpacity(0.15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: isActive ? context.primary : Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 36,
                                  child: GestureDetector(
                                    onTap: (isActive || isDone) ? null : () {
                                      setState(() {
                                        setData.isDropSet = !setData.isDropSet;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      decoration: BoxDecoration(
                                        color: setData.isDropSet ? Colors.orangeAccent.withOpacity(0.2) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Center(
                                        child: Text(
                                            setData.isDropSet ? 'DROP' : '${index + 1}',
                                            style: TextStyle(
                                                color: setData.isDropSet ? Colors.orangeAccent : (isActive ? context.primary : context.text),
                                                fontSize: setData.isDropSet ? 10 : 16,
                                                fontWeight: FontWeight.bold
                                            )
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(8)),
                                    child: TextField(
                                      enabled: isActive || isDone,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: isDone ? context.textSecondary : context.text),
                                      decoration: InputDecoration(border: InputBorder.none, hintText: setData.weight, hintStyle: TextStyle(color: isDone ? context.textSecondary : context.textSecondary)),
                                      onChanged: (val) {
                                        setState(() {
                                          setData.weight = val;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(color: context.bg, borderRadius: BorderRadius.circular(8)),
                                    child: TextField(
                                      enabled: isActive || isDone,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: isDone ? context.textSecondary : context.text),
                                      decoration: InputDecoration(border: InputBorder.none, hintText: setData.reps, hintStyle: TextStyle(color: isDone ? context.textSecondary : context.textSecondary)),
                                      onChanged: (val) {
                                        setState(() {
                                          setData.reps = val;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 32,
                                  child: Icon(
                                    isDone ? Icons.check_circle : (isActive ? Icons.play_circle_fill : Icons.circle_outlined),
                                    color: isDone ? Colors.green : (isActive ? context.primary : context.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _completeSet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('COMPLETE SET ${_currentSetIndex + 1}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestScreen() {
    return Scaffold(
      backgroundColor: context.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('REST TIME', style: TextStyle(color: context.textSecondary, fontSize: 20, letterSpacing: 2)),
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: _restSeconds / 60,
                    strokeWidth: 8,
                    backgroundColor: context.surface,
                    valueColor: AlwaysStoppedAnimation<Color>(context.primary),
                  ),
                ),
                Text(_formatTime(_restSeconds), style: TextStyle(color: context.text, fontSize: 48, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 60),
            TextButton.icon(
              onPressed: _skipRest,
              icon: Icon(Icons.fast_forward, color: context.primary),
              label: Text('SKIP REST', style: TextStyle(color: context.primary, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}