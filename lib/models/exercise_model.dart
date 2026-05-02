class ExerciseModel {
  final String id;
  final String name;
  final String bodyPart;
  final String targetMuscle;
  final String equipment;
  final String gifUrl;
  final List<String> instructions;
  final double metValue;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.bodyPart,
    required this.targetMuscle,
    required this.equipment,
    required this.gifUrl,
    required this.instructions,
    this.metValue = 5.0,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['exerciseId'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      bodyPart: json['bodyPart'] ?? '',
      targetMuscle: json['target'] ?? (json['targetMuscles'] != null && json['targetMuscles'].isNotEmpty ? json['targetMuscles'][0] : ''),
      equipment: json['equipment'] ?? (json['equipments'] != null && json['equipments'].isNotEmpty ? json['equipments'][0] : ''),
      gifUrl: json['gifUrl'] ?? '',
      instructions: List<String>.from(json['instructions'] ?? []),
      metValue: json['metValue']?.toDouble() ?? 5.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bodyPart': bodyPart,
      'targetMuscle': targetMuscle,
      'equipment': equipment,
      'gifUrl': gifUrl,
      'instructions': instructions,
      'metValue': metValue,
    };
  }
}