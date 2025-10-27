class Exercise {
  final String name;
  final String target;
  final String bodyPart;
  final String equipment;
  final String difficulty;
  final String description;
  final List<String> instructions;

  Exercise({
    required this.name,
    required this.target,
    required this.bodyPart,
    required this.equipment,
    required this.difficulty,
    required this.description,
    required this.instructions,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      name: json['name'] ?? '',
      target: json['target'] ?? '',
      bodyPart: json['bodyPart'] ?? '',
      equipment: json['equipment'] ?? '',
      difficulty: json['difficulty'] ?? '',
      description: json['description'] ?? '',
      instructions: List<String>.from(json['instructions'] ?? []),
    );
  }
}
