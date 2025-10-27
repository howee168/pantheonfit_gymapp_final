// lib/widgets/exercise_search_delegate.dart
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../services/exercise_api.dart';

class ExerciseSearchDelegate extends SearchDelegate<Exercise?> {
  // Local database of common exercises with instructions
  final List<Map<String, dynamic>> _localExercises = [
    {
      'name': 'Push Ups',
      'target': 'Chest',
      'bodyPart': 'Upper Body',
      'equipment': 'Body Weight',
      'difficulty': 'Beginner',
      'description': 'Classic bodyweight exercise for chest, shoulders, and triceps',
      'instructions': [
        'Start in a plank position with hands shoulder-width apart',
        'Keep your body in a straight line from head to heels',
        'Lower your body until chest nearly touches the floor',
        'Push back up to starting position',
        'Keep core engaged throughout the movement'
      ],
    },
    {
      'name': 'Squats',
      'target': 'Legs',
      'bodyPart': 'Lower Body',
      'equipment': 'Body Weight',
      'difficulty': 'Beginner',
      'description': 'Fundamental lower body exercise for legs and glutes',
      'instructions': [
        'Stand with feet shoulder-width apart',
        'Lower your hips back and down as if sitting in a chair',
        'Keep chest up and knees tracking over toes',
        'Lower until thighs are parallel to ground',
        'Drive through heels to return to standing'
      ],
    },
    {
      'name': 'Pull Ups',
      'target': 'Back',
      'bodyPart': 'Upper Body',
      'equipment': 'Pull-up Bar',
      'difficulty': 'Intermediate',
      'description': 'Upper body pulling exercise for back and biceps',
      'instructions': [
        'Hang from a pull-up bar with palms facing away',
        'Pull your body up until chin clears the bar',
        'Lower yourself back down with control',
        'Keep shoulders engaged and avoid swinging',
        'Focus on using back muscles, not just arms'
      ],
    },
    {
      'name': 'Plank',
      'target': 'Core',
      'bodyPart': 'Core',
      'equipment': 'Body Weight',
      'difficulty': 'Beginner',
      'description': 'Isometric core strengthening exercise',
      'instructions': [
        'Start in push-up position on forearms',
        'Keep body in straight line from head to heels',
        'Engage core and avoid letting hips sag or rise',
        'Keep neck neutral, looking at floor',
        'Hold position for desired time'
      ],
    },
  ];

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.length < 3) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('Type at least 3 characters to search'),
          ],
        ),
      );
    }

    final localResults = _searchLocalExercises(query);

    return FutureBuilder<List<Exercise>>(
      future: ExerciseApi.searchExercises(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          if (localResults.isNotEmpty) {
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  color: Colors.blue.withOpacity(0.1),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Loading more exercises...'),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildExerciseList(context, localResults),
                ),
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          if (localResults.isNotEmpty) {
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  color: Colors.orange.withOpacity(0.1),
                  child: Text(
                    'Showing local results only (API unavailable)',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: _buildExerciseList(context, localResults),
                ),
              ],
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red),
                SizedBox(height: 16),
                Text('Error loading exercises'),
                SizedBox(height: 8),
                Text(
                  'Check your internet connection',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final apiExercises = snapshot.data!.map((ex) => {
          'name': ex.name,
          'target': ex.target,
          'bodyPart': ex.bodyPart,
          'equipment': ex.equipment,
          'difficulty': ex.difficulty.isNotEmpty ? ex.difficulty : 'Intermediate',
          'description': ex.description.isNotEmpty ? ex.description : 'Target: ${ex.target}',
          'instructions': ex.instructions.isNotEmpty ? ex.instructions : ['No instructions available'],
        }).toList();

        final allExercises = [...localResults];
        for (var apiEx in apiExercises) {
          final isDuplicate = localResults.any(
                  (local) => local['name'].toLowerCase() == apiEx['name']
          );
          if (!isDuplicate) {
            allExercises.add(apiEx);
          }
        }

        if (allExercises.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text('No exercises found'),
              ],
            ),
          );
        }

        return _buildExerciseList(context, allExercises);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text('Popular Exercises', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          ..._localExercises.map((ex) => Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(Icons.fitness_center, color: Theme.of(context).primaryColor),
              title: Text(ex['name']),
              subtitle: Text('${ex['target']} • ${ex['difficulty']}'),
              onTap: () => _showExerciseDetails(context, ex),
            ),
          )),
        ],
      );
    }

    final suggestions = _searchLocalExercises(query);
    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final ex = suggestions[index];
        return ListTile(
          leading: Icon(Icons.fitness_center),
          title: Text(ex['name']),
          subtitle: Text('${ex['target']} • ${ex['difficulty']}'),
          onTap: () => _showExerciseDetails(context, ex),
        );
      },
    );
  }

  List<Map<String, dynamic>> _searchLocalExercises(String searchQuery) {
    if (searchQuery.isEmpty) return [];
    final lowerQuery = searchQuery.toLowerCase();
    return _localExercises.where((ex) =>
    ex['name'].toLowerCase().contains(lowerQuery) ||
        ex['target'].toLowerCase().contains(lowerQuery)
    ).toList();
  }

  Widget _buildExerciseList(BuildContext context, List<Map<String, dynamic>> exercises) {
    return ListView.builder(
      padding: EdgeInsets.all(8),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final ex = exercises[index];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: Icon(Icons.fitness_center, color: Theme.of(context).primaryColor),
            title: Text(ex['name'], style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${ex['target']} • ${ex['equipment']}'),
            trailing: Icon(Icons.info_outline),
            onTap: () => _showExerciseDetails(context, ex),
          ),
        );
      },
    );
  }

  void _showExerciseDetails(BuildContext context, Map<String, dynamic> exercise) {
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
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise['name'],
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            exercise['description'] ?? '',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Instructions:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    if (exercise['instructions'] != null)
                      ...(exercise['instructions'] as List).asMap().entries.map((entry) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text('${entry.key + 1}', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(child: Text(entry.value, style: TextStyle(height: 1.5))),
                            ],
                          ),
                        );
                      }),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          close(context, Exercise(
                            name: exercise['name'],
                            target: exercise['target'],
                            bodyPart: exercise['bodyPart'],
                            equipment: exercise['equipment'],
                            difficulty: exercise['difficulty'] ?? 'Intermediate',
                            description: exercise['description'] ?? '',
                            instructions: List<String>.from(exercise['instructions'] ?? []),
                          ));
                        },
                        icon: Icon(Icons.add),
                        label: Text('Add to Workout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}