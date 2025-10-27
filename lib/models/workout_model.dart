// lib/models/workout_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutModel {
  final String id;
  final String userId;
  final String name;
  final String category;
  final List<WorkoutExercise> exercises;
  final int duration; // in minutes
  final int caloriesBurned;
  final String difficulty;
  final DateTime completedAt;
  final Map<String, dynamic> notes;

  WorkoutModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.exercises,
    required this.duration,
    required this.caloriesBurned,
    required this.difficulty,
    required this.completedAt,
    this.notes = const {},
  });

  factory WorkoutModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return WorkoutModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      exercises: (data['exercises'] as List?)
          ?.map((e) => WorkoutExercise.fromMap(e))
          .toList() ?? [],
      duration: data['duration'] ?? 0,
      caloriesBurned: data['caloriesBurned'] ?? 0,
      difficulty: data['difficulty'] ?? 'Beginner',
      completedAt: (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'] ?? {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'category': category,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'duration': duration,
      'caloriesBurned': caloriesBurned,
      'difficulty': difficulty,
      'completedAt': Timestamp.fromDate(completedAt),
      'notes': notes,
    };
  }

  WorkoutModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    List<WorkoutExercise>? exercises,
    int? duration,
    int? caloriesBurned,
    String? difficulty,
    DateTime? completedAt,
    Map<String, dynamic>? notes,
  }) {
    return WorkoutModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      exercises: exercises ?? this.exercises,
      duration: duration ?? this.duration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      difficulty: difficulty ?? this.difficulty,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }
}

class WorkoutExercise {
  final String name;
  final String muscle;
  final int sets;
  final int reps;
  final double weight; // in kg
  final int duration; // in seconds
  final int restTime; // in seconds
  final bool isCompleted;

  WorkoutExercise({
    required this.name,
    required this.muscle,
    this.sets = 3,
    this.reps = 10,
    this.weight = 0,
    this.duration = 0,
    this.restTime = 60,
    this.isCompleted = false,
  });

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      name: map['name'] ?? '',
      muscle: map['muscle'] ?? '',
      sets: map['sets'] ?? 3,
      reps: map['reps'] ?? 10,
      weight: (map['weight'] ?? 0).toDouble(),
      duration: map['duration'] ?? 0,
      restTime: map['restTime'] ?? 60,
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscle': muscle,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'duration': duration,
      'restTime': restTime,
      'isCompleted': isCompleted,
    };
  }

  WorkoutExercise copyWith({
    String? name,
    String? muscle,
    int? sets,
    int? reps,
    double? weight,
    int? duration,
    int? restTime,
    bool? isCompleted,
  }) {
    return WorkoutExercise(
      name: name ?? this.name,
      muscle: muscle ?? this.muscle,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      duration: duration ?? this.duration,
      restTime: restTime ?? this.restTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}