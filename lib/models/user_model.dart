// lib/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final int age;
  final double height; // in cm
  final double weight; // in kg
  final String fitnessGoal;
  final String fitnessLevel;
  final List<String> preferredWorkoutDays;
  final Map<String, dynamic> personalRecords;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final int workoutStreak;
  final int totalWorkouts;
  final double totalCaloriesBurned;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.height,
    required this.weight,
    required this.fitnessGoal,
    this.fitnessLevel = 'Beginner',
    this.preferredWorkoutDays = const [],
    this.personalRecords = const {},
    required this.createdAt,
    DateTime? lastUpdated,
    this.workoutStreak = 0,
    this.totalWorkouts = 0,
    this.totalCaloriesBurned = 0,
  }) : lastUpdated = lastUpdated ?? createdAt;

  // Calculate BMI
  double get bmi {
    if (height <= 0 || weight <= 0) return 0;
    final heightInMeters = height / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  // Get BMI category
  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25) return 'Normal';
    if (bmiValue < 30) return 'Overweight';
    return 'Obese';
  }

  // Create from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      age: data['age']?.toInt() ?? 0,
      height: data['height']?.toDouble() ?? 0.0,
      weight: data['weight']?.toDouble() ?? 0.0,
      fitnessGoal: data['fitnessGoal'] ?? '',
      fitnessLevel: data['fitnessLevel'] ?? 'Beginner',
      preferredWorkoutDays: List<String>.from(data['preferredWorkoutDays'] ?? []),
      personalRecords: data['personalRecords'] ?? {},
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      workoutStreak: data['workoutStreak']?.toInt() ?? 0,
      totalWorkouts: data['totalWorkouts']?.toInt() ?? 0,
      totalCaloriesBurned: data['totalCaloriesBurned']?.toDouble() ?? 0.0,
    );
  }

  // Create from JSON/Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      age: map['age']?.toInt() ?? 0,
      height: map['height']?.toDouble() ?? 0.0,
      weight: map['weight']?.toDouble() ?? 0.0,
      fitnessGoal: map['fitnessGoal'] ?? '',
      fitnessLevel: map['fitnessLevel'] ?? 'Beginner',
      preferredWorkoutDays: List<String>.from(map['preferredWorkoutDays'] ?? []),
      personalRecords: map['personalRecords'] ?? {},
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['lastUpdated'] ?? 0),
      workoutStreak: map['workoutStreak']?.toInt() ?? 0,
      totalWorkouts: map['totalWorkouts']?.toInt() ?? 0,
      totalCaloriesBurned: map['totalCaloriesBurned']?.toDouble() ?? 0.0,
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
      'height': height,
      'weight': weight,
      'fitnessGoal': fitnessGoal,
      'fitnessLevel': fitnessLevel,
      'preferredWorkoutDays': preferredWorkoutDays,
      'personalRecords': personalRecords,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'workoutStreak': workoutStreak,
      'totalWorkouts': totalWorkouts,
      'totalCaloriesBurned': totalCaloriesBurned,
      'bmi': bmi,
      'bmiCategory': bmiCategory,
    };
  }

  // Create copy with updated fields
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
    double? height,
    double? weight,
    String? fitnessGoal,
    String? fitnessLevel,
    List<String>? preferredWorkoutDays,
    Map<String, dynamic>? personalRecords,
    DateTime? createdAt,
    DateTime? lastUpdated,
    int? workoutStreak,
    int? totalWorkouts,
    double? totalCaloriesBurned,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      preferredWorkoutDays: preferredWorkoutDays ?? this.preferredWorkoutDays,
      personalRecords: personalRecords ?? this.personalRecords,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? DateTime.now(),
      workoutStreak: workoutStreak ?? this.workoutStreak,
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      totalCaloriesBurned: totalCaloriesBurned ?? this.totalCaloriesBurned,
    );
  }

  @override
  String toString() {
    return 'UserModel{id: $id, name: $name, email: $email, fitnessLevel: $fitnessLevel}';
  }
}