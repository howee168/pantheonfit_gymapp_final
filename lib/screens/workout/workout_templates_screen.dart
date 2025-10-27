// lib/screens/workout/workout_templates_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/workout_model.dart';
import 'active_workout_screen.dart';

class WorkoutTemplatesScreen extends StatefulWidget {
  @override
  _WorkoutTemplatesScreenState createState() => _WorkoutTemplatesScreenState();
}

class _WorkoutTemplatesScreenState extends State<WorkoutTemplatesScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
    'Upper Body',
    'Lower Body',
    'Full Body',
    'Core',
    'Cardio',
  ];

  final List<WorkoutTemplate> _templates = [
    // Beginner Templates
    WorkoutTemplate(
      name: 'Beginner Full Body',
      category: 'Beginner',
      difficulty: 'Beginner',
      duration: 30,
      description: 'Perfect starting point for fitness beginners',
      exercises: [
        WorkoutExercise(name: 'Bodyweight Squats', muscle: 'Legs', sets: 3, reps: 12),
        WorkoutExercise(name: 'Push Ups (Knees)', muscle: 'Chest', sets: 3, reps: 8),
        WorkoutExercise(name: 'Bent Over Rows', muscle: 'Back', sets: 3, reps: 10),
        WorkoutExercise(name: 'Plank Hold', muscle: 'Core', sets: 3, reps: 1, duration: 20),
        WorkoutExercise(name: 'Standing Calf Raises', muscle: 'Legs', sets: 3, reps: 15),
      ],
    ),
    WorkoutTemplate(
      name: 'Beginner Upper Body',
      category: 'Beginner',
      difficulty: 'Beginner',
      duration: 25,
      description: 'Build upper body strength gradually',
      exercises: [
        WorkoutExercise(name: 'Wall Push Ups', muscle: 'Chest', sets: 3, reps: 12),
        WorkoutExercise(name: 'Dumbbell Rows', muscle: 'Back', sets: 3, reps: 10, weight: 5),
        WorkoutExercise(name: 'Shoulder Press', muscle: 'Shoulders', sets: 3, reps: 10, weight: 5),
        WorkoutExercise(name: 'Bicep Curls', muscle: 'Arms', sets: 3, reps: 12, weight: 5),
        WorkoutExercise(name: 'Tricep Extensions', muscle: 'Arms', sets: 3, reps: 12, weight: 5),
      ],
    ),

    // Intermediate Templates
    WorkoutTemplate(
      name: 'Push Day',
      category: 'Intermediate',
      difficulty: 'Intermediate',
      duration: 45,
      description: 'Focus on chest, shoulders, and triceps',
      exercises: [
        WorkoutExercise(name: 'Barbell Bench Press', muscle: 'Chest', sets: 4, reps: 8, weight: 60),
        WorkoutExercise(name: 'Incline Dumbbell Press', muscle: 'Chest', sets: 3, reps: 10, weight: 20),
        WorkoutExercise(name: 'Shoulder Press', muscle: 'Shoulders', sets: 4, reps: 10, weight: 15),
        WorkoutExercise(name: 'Lateral Raises', muscle: 'Shoulders', sets: 3, reps: 12, weight: 10),
        WorkoutExercise(name: 'Tricep Dips', muscle: 'Arms', sets: 3, reps: 12),
        WorkoutExercise(name: 'Overhead Tricep Extension', muscle: 'Arms', sets: 3, reps: 12, weight: 15),
      ],
    ),
    WorkoutTemplate(
      name: 'Pull Day',
      category: 'Intermediate',
      difficulty: 'Intermediate',
      duration: 45,
      description: 'Target back and biceps',
      exercises: [
        WorkoutExercise(name: 'Pull Ups', muscle: 'Back', sets: 4, reps: 8),
        WorkoutExercise(name: 'Barbell Rows', muscle: 'Back', sets: 4, reps: 10, weight: 50),
        WorkoutExercise(name: 'Lat Pulldown', muscle: 'Back', sets: 3, reps: 12, weight: 40),
        WorkoutExercise(name: 'Face Pulls', muscle: 'Back', sets: 3, reps: 15, weight: 20),
        WorkoutExercise(name: 'Barbell Curls', muscle: 'Arms', sets: 3, reps: 10, weight: 20),
        WorkoutExercise(name: 'Hammer Curls', muscle: 'Arms', sets: 3, reps: 12, weight: 12),
      ],
    ),
    WorkoutTemplate(
      name: 'Leg Day',
      category: 'Intermediate',
      difficulty: 'Intermediate',
      duration: 50,
      description: 'Complete lower body workout',
      exercises: [
        WorkoutExercise(name: 'Barbell Squats', muscle: 'Legs', sets: 4, reps: 10, weight: 80),
        WorkoutExercise(name: 'Romanian Deadlifts', muscle: 'Legs', sets: 4, reps: 10, weight: 60),
        WorkoutExercise(name: 'Leg Press', muscle: 'Legs', sets: 3, reps: 12, weight: 100),
        WorkoutExercise(name: 'Leg Curls', muscle: 'Legs', sets: 3, reps: 12, weight: 40),
        WorkoutExercise(name: 'Leg Extensions', muscle: 'Legs', sets: 3, reps: 12, weight: 40),
        WorkoutExercise(name: 'Calf Raises', muscle: 'Legs', sets: 4, reps: 15, weight: 30),
      ],
    ),

    // Advanced Templates
    WorkoutTemplate(
      name: 'Advanced Strength',
      category: 'Advanced',
      difficulty: 'Advanced',
      duration: 60,
      description: 'High intensity strength building',
      exercises: [
        WorkoutExercise(name: 'Deadlifts', muscle: 'Back', sets: 5, reps: 5, weight: 100),
        WorkoutExercise(name: 'Barbell Squats', muscle: 'Legs', sets: 5, reps: 5, weight: 100),
        WorkoutExercise(name: 'Bench Press', muscle: 'Chest', sets: 5, reps: 5, weight: 80),
        WorkoutExercise(name: 'Overhead Press', muscle: 'Shoulders', sets: 4, reps: 6, weight: 50),
        WorkoutExercise(name: 'Weighted Pull Ups', muscle: 'Back', sets: 4, reps: 6, weight: 10),
      ],
    ),
    WorkoutTemplate(
      name: 'HIIT Full Body',
      category: 'Advanced',
      difficulty: 'Advanced',
      duration: 30,
      description: 'High intensity interval training',
      exercises: [
        WorkoutExercise(name: 'Burpees', muscle: 'Full Body', sets: 4, reps: 15),
        WorkoutExercise(name: 'Mountain Climbers', muscle: 'Core', sets: 4, reps: 20),
        WorkoutExercise(name: 'Jump Squats', muscle: 'Legs', sets: 4, reps: 15),
        WorkoutExercise(name: 'Push Up to T', muscle: 'Chest', sets: 4, reps: 12),
        WorkoutExercise(name: 'Box Jumps', muscle: 'Legs', sets: 4, reps: 12),
        WorkoutExercise(name: 'High Knees', muscle: 'Cardio', sets: 4, reps: 30, duration: 30),
      ],
    ),

    // Core Templates
    WorkoutTemplate(
      name: 'Core Crusher',
      category: 'Core',
      difficulty: 'Intermediate',
      duration: 20,
      description: 'Intensive core workout',
      exercises: [
        WorkoutExercise(name: 'Plank', muscle: 'Core', sets: 3, reps: 1, duration: 60),
        WorkoutExercise(name: 'Russian Twists', muscle: 'Core', sets: 3, reps: 20),
        WorkoutExercise(name: 'Bicycle Crunches', muscle: 'Core', sets: 3, reps: 20),
        WorkoutExercise(name: 'Leg Raises', muscle: 'Core', sets: 3, reps: 15),
        WorkoutExercise(name: 'Mountain Climbers', muscle: 'Core', sets: 3, reps: 20),
        WorkoutExercise(name: 'Dead Bug', muscle: 'Core', sets: 3, reps: 15),
      ],
    ),

    // Cardio Templates
    WorkoutTemplate(
      name: 'Cardio Blast',
      category: 'Cardio',
      difficulty: 'Intermediate',
      duration: 25,
      description: 'Get your heart pumping',
      exercises: [
        WorkoutExercise(name: 'Jumping Jacks', muscle: 'Cardio', sets: 3, reps: 30),
        WorkoutExercise(name: 'High Knees', muscle: 'Cardio', sets: 3, reps: 30, duration: 30),
        WorkoutExercise(name: 'Burpees', muscle: 'Full Body', sets: 3, reps: 12),
        WorkoutExercise(name: 'Mountain Climbers', muscle: 'Core', sets: 3, reps: 20),
        WorkoutExercise(name: 'Jump Squats', muscle: 'Legs', sets: 3, reps: 15),
      ],
    ),
  ];

  List<WorkoutTemplate> get _filteredTemplates {
    if (_selectedCategory == 'All') {
      return _templates;
    }
    return _templates.where((t) =>
    t.category == _selectedCategory || t.difficulty == _selectedCategory
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout Templates'),
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: _filteredTemplates.isEmpty
                ? Center(child: Text('No templates in this category'))
                : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _filteredTemplates.length,
              itemBuilder: (context, index) {
                return _buildTemplateCard(_filteredTemplates[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;

          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
              },
              backgroundColor: Colors.grey[200],
              selectedColor: Theme.of(context).primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTemplateCard(WorkoutTemplate template) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showTemplateDetails(template),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(template.difficulty).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: _getDifficultyColor(template.difficulty),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          template.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          template.description,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  _buildChip(
                    template.difficulty,
                    _getDifficultyColor(template.difficulty),
                    Icons.speed,
                  ),
                  SizedBox(width: 8),
                  _buildChip(
                    '${template.duration} min',
                    Colors.blue,
                    Icons.timer,
                  ),
                  SizedBox(width: 8),
                  _buildChip(
                    '${template.exercises.length} exercises',
                    Colors.green,
                    Icons.list,
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _showTemplateDetails(template),
                    icon: Icon(Icons.visibility, size: 18),
                    label: Text('Details'),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _startWorkout(template),
                    icon: Icon(Icons.play_arrow),
                    label: Text('Start'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  void _showTemplateDetails(WorkoutTemplate template) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            template.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      template.description,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        _buildChip(
                          template.difficulty,
                          Colors.white,
                          Icons.speed,
                        ),
                        SizedBox(width: 8),
                        _buildChip(
                          '${template.duration} min',
                          Colors.white,
                          Icons.timer,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: template.exercises.length,
                itemBuilder: (context, index) {
                  final exercise = template.exercises[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exercise.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${exercise.sets} sets × ${exercise.reps} reps${exercise.weight > 0 ? ' @ ${exercise.weight}kg' : ''}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _startWorkout(template);
                  },
                  icon: Icon(Icons.play_arrow),
                  label: Text('Start Workout', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startWorkout(WorkoutTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(
          workoutName: template.name,
          exercises: template.exercises,
        ),
      ),
    );
  }
}

class WorkoutTemplate {
  final String name;
  final String category;
  final String difficulty;
  final int duration;
  final String description;
  final List<WorkoutExercise> exercises;

  WorkoutTemplate({
    required this.name,
    required this.category,
    required this.difficulty,
    required this.duration,
    required this.description,
    required this.exercises,
  });
}