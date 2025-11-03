// lib/screens/workout/workout_planner_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/exercise_tile.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/exercise_search_delegate.dart';
import '../../models/workout_model.dart';
import '../../services/error_handler.dart';
import 'active_workout_screen.dart';

class WorkoutPlannerScreen extends StatefulWidget {
  @override
  _WorkoutPlannerScreenState createState() => _WorkoutPlannerScreenState();
}

class _WorkoutPlannerScreenState extends State<WorkoutPlannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 1;
  bool _isLoading = true;

  List<Map<String, dynamic>> _savedWorkouts = [];
  List<WorkoutExercise> _currentWorkoutExercises = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSavedWorkouts();
  }

  Future<void> _loadSavedWorkouts() async {
    setState(() => _isLoading = true);
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        print('🔍 Loading workouts for user: ${currentUser.uid}');

        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('workout_plans')
            .where('userId', isEqualTo: currentUser.uid)
            .orderBy('createdAt', descending: true)
            .get();

        print('📦 Found ${snapshot.docs.length} workouts');

        List<Map<String, dynamic>> loadedWorkouts = [];

        for (var doc in snapshot.docs) {
          try {
            final data = doc.data() as Map<String, dynamic>;
            print('📄 Loading workout: ${data['name']}');

            // Parse exercises properly
            List<WorkoutExercise> exercises = [];
            if (data['exercises'] != null) {
              final exercisesList = data['exercises'] as List;
              for (var e in exercisesList) {
                try {
                  exercises.add(WorkoutExercise.fromMap(e as Map<String, dynamic>));
                } catch (e) {
                  print('⚠️ Error parsing exercise: $e');
                }
              }
            }

            loadedWorkouts.add({
              'id': doc.id,
              'name': data['name'] ?? 'Unnamed Workout',
              'exercises': exercises,
              'category': data['category'] ?? '',
              'difficulty': data['difficulty'] ?? 'Intermediate',
            });

            print('✅ Loaded: ${data['name']} with ${exercises.length} exercises');
          } catch (e) {
            print('❌ Error loading workout doc ${doc.id}: $e');
          }
        }

        setState(() {
          _savedWorkouts = loadedWorkouts;
        });

        print('✅ Total workouts loaded: ${_savedWorkouts.length}');
      } else {
        print('❌ No user logged in');
      }
    } catch (e) {
      print('❌ Error loading workouts: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading workouts: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout Planner'),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () async {
              final result = await showSearch(
                context: context,
                delegate: ExerciseSearchDelegate(),
              );
              if (result != null) {
                _showAddExerciseDialog(result.name, result.target);
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
          unselectedLabelColor: (Theme.of(context).appBarTheme.foregroundColor ?? Colors.white).withOpacity(0.6),
          indicatorColor: Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
          tabs: [
            Tab(text: 'My Workouts', icon: Icon(Icons.bookmark, size: 20)),
            Tab(text: 'Create New', icon: Icon(Icons.add_circle, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSavedWorkoutsTab(),
          _buildCreateWorkoutTab(),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _navigateToScreen(index);
        },
      ),
    );
  }

  Widget _buildSavedWorkoutsTab() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_savedWorkouts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, size: 80, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              'No saved workouts',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Create your first workout plan!',
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _tabController.animateTo(1);
              },
              icon: Icon(Icons.add),
              label: Text('Create Workout'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSavedWorkouts,
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: _savedWorkouts.length,
        itemBuilder: (context, index) {
          final workout = _savedWorkouts[index];
          return _buildSavedWorkoutCard(workout);
        },
      ),
    );
  }

  Widget _buildSavedWorkoutCard(Map<String, dynamic> workout) {
    List<WorkoutExercise> exercises = workout['exercises'] as List<WorkoutExercise>;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showWorkoutDetailsDialog(workout),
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
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout['name'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${exercises.length} exercises • ${workout['difficulty']}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    icon: Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'delete') {
                        _deleteWorkout(workout['id']);
                      } else if (value == 'edit') {
                        _editWorkout(workout);
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 16),
              Divider(),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _showWorkoutDetailsDialog(workout),
                    icon: Icon(Icons.visibility, size: 18),
                    label: Text('View Details'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _startWorkout(exercises, workout['name']),
                    icon: Icon(Icons.play_arrow),
                    label: Text('Start'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateWorkoutTab() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16),
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Workout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                '${_currentWorkoutExercises.length} exercises added',
                style: TextStyle(color: Colors.grey[700]),
              ),
              if (_currentWorkoutExercises.isNotEmpty) ...[
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          setState(() => _currentWorkoutExercises.clear());
                        },
                        icon: Icon(Icons.clear),
                        label: Text('Clear All'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _saveCurrentWorkout,
                        icon: Icon(Icons.save),
                        label: Text('Save Workout'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _currentWorkoutExercises.isEmpty
              ? _buildEmptyWorkoutState()
              : _buildExerciseList(),
        ),
      ],
    );
  }

  Widget _buildEmptyWorkoutState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_outline, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'Add exercises to create a workout',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text(
            'Search for exercises or choose from templates',
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final result = await showSearch(
                context: context,
                delegate: ExerciseSearchDelegate(),
              );
              if (result != null) {
                _showAddExerciseDialog(result.name, result.target);
              }
            },
            icon: Icon(Icons.search),
            label: Text('Search Exercises'),
          ),
          SizedBox(height: 12),
          TextButton.icon(
            onPressed: _showQuickTemplates,
            icon: Icon(Icons.bookmark_border),
            label: Text('Use Template'),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList() {
    return ReorderableListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _currentWorkoutExercises.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final item = _currentWorkoutExercises.removeAt(oldIndex);
          _currentWorkoutExercises.insert(newIndex, item);
        });
      },
      itemBuilder: (context, index) {
        final exercise = _currentWorkoutExercises[index];
        return Card(
          key: ValueKey(exercise.name + index.toString()),
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              exercise.name,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${exercise.sets} sets × ${exercise.reps} reps${exercise.weight > 0 ? ' @ ${exercise.weight}kg' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, size: 20),
                  onPressed: () => _editExerciseInWorkout(index),
                ),
                IconButton(
                  icon: Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _currentWorkoutExercises.removeAt(index);
                    });
                  },
                ),
                Icon(Icons.drag_handle),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddExerciseDialog(String exerciseName, String muscle) {
    final setsController = TextEditingController(text: '3');
    final repsController = TextEditingController(text: '12');
    final weightController = TextEditingController(text: '0');
    final restController = TextEditingController(text: '60');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $exerciseName'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: setsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Sets',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.repeat),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: repsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.fitness_center),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: restController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Rest Time (seconds)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentWorkoutExercises.add(
                  WorkoutExercise(
                    name: exerciseName,
                    muscle: muscle,
                    sets: int.tryParse(setsController.text) ?? 3,
                    reps: int.tryParse(repsController.text) ?? 12,
                    weight: double.tryParse(weightController.text) ?? 0,
                    restTime: int.tryParse(restController.text) ?? 60,
                  ),
                );
              });
              Navigator.pop(context);
              context.showSuccess('Exercise added!');
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editExerciseInWorkout(int index) {
    final exercise = _currentWorkoutExercises[index];
    final setsController = TextEditingController(text: exercise.sets.toString());
    final repsController = TextEditingController(text: exercise.reps.toString());
    final weightController = TextEditingController(text: exercise.weight.toString());
    final restController = TextEditingController(text: exercise.restTime.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${exercise.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: setsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Sets',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: repsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: restController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Rest Time (seconds)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentWorkoutExercises[index] = exercise.copyWith(
                  sets: int.tryParse(setsController.text) ?? exercise.sets,
                  reps: int.tryParse(repsController.text) ?? exercise.reps,
                  weight: double.tryParse(weightController.text) ?? exercise.weight,
                  restTime: int.tryParse(restController.text) ?? exercise.restTime,
                );
              });
              Navigator.pop(context);
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCurrentWorkout() async {
    if (_currentWorkoutExercises.isEmpty) {
      context.showWarning('Add at least one exercise');
      return;
    }

    final nameController = TextEditingController();
    String selectedDifficulty = 'Intermediate';

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Save Workout'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Workout Name',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Upper Body Strength',
                ),
                autofocus: true,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedDifficulty,
                decoration: InputDecoration(
                  labelText: 'Difficulty',
                  border: OutlineInputBorder(),
                ),
                items: ['Beginner', 'Intermediate', 'Advanced']
                    .map((level) => DropdownMenuItem(
                  value: level,
                  child: Text(level),
                ))
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedDifficulty = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please enter a workout name')),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'name': nameController.text.trim(),
                  'difficulty': selectedDifficulty,
                });
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (result == null || result['name'].toString().isEmpty) {
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Saving workout...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('No user logged in');
      }

      print('💾 Saving workout: ${result['name']}');
      print('📝 Exercises count: ${_currentWorkoutExercises.length}');

      // Convert exercises to map
      List<Map<String, dynamic>> exerciseMaps = _currentWorkoutExercises
          .map((e) => e.toMap())
          .toList();

      print('📋 Exercise maps: $exerciseMaps');

      // Save to Firestore
      DocumentReference docRef = await FirebaseFirestore.instance
          .collection('workout_plans')
          .add({
        'userId': currentUser.uid,
        'name': result['name'],
        'exercises': exerciseMaps,
        'category': _currentWorkoutExercises.first.muscle,
        'difficulty': result['difficulty'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ Saved with ID: ${docRef.id}');

      // Wait a moment for Firestore to process
      await Future.delayed(Duration(milliseconds: 500));

      // Clear current exercises
      setState(() {
        _currentWorkoutExercises.clear();
      });

      // Reload workouts
      print('🔄 Reloading workouts...');
      await _loadSavedWorkouts();

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Switch to My Workouts tab
      if (mounted) {
        await Future.delayed(Duration(milliseconds: 100));
        _tabController.animateTo(0);
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Workout saved! (${_savedWorkouts.length} total)'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }

      print('🎉 Save complete! Total workouts: ${_savedWorkouts.length}');
    } catch (e) {
      print('❌ Error saving workout: $e');

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Failed to save: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _deleteWorkout(String workoutId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Workout'),
        content: Text('Are you sure you want to delete this workout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('workout_plans')
            .doc(workoutId)
            .delete();
        await _loadSavedWorkouts();
        if (mounted) {
          context.showSuccess('Workout deleted');
        }
      } catch (e) {
        if (mounted) {
          context.showError('Failed to delete workout');
        }
      }
    }
  }

  void _editWorkout(Map<String, dynamic> workout) {
    setState(() {
      _currentWorkoutExercises = List<WorkoutExercise>.from(workout['exercises']);
      _tabController.animateTo(1);
    });

    _deleteWorkout(workout['id']);
  }

  void _startWorkout(List<WorkoutExercise> exercises, String name) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(
          workoutName: name,
          exercises: exercises,
        ),
      ),
    ).then((_) => _loadSavedWorkouts());
  }

  void _showWorkoutDetailsDialog(Map<String, dynamic> workout) {
    List<WorkoutExercise> exercises = workout['exercises'] as List<WorkoutExercise>;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(workout['name']),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(workout['difficulty']),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  ),
                  SizedBox(width: 8),
                  Chip(
                    label: Text('${exercises.length} exercises'),
                    backgroundColor: Colors.orange.withOpacity(0.1),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'Exercises:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              ...exercises.asMap().entries.map((entry) {
                final index = entry.key;
                final exercise = entry.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: 8),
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
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exercise.name,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${exercise.sets} sets × ${exercise.reps} reps${exercise.weight > 0 ? ' @ ${exercise.weight}kg' : ''}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _startWorkout(exercises, workout['name']);
            },
            icon: Icon(Icons.play_arrow),
            label: Text('Start'),
          ),
        ],
      ),
    );
  }

  void _showQuickTemplates() {
    final templates = {
      'Full Body Beginner': [
        WorkoutExercise(name: 'Push Ups', muscle: 'Chest', sets: 3, reps: 10),
        WorkoutExercise(name: 'Bodyweight Squats', muscle: 'Legs', sets: 3, reps: 15),
        WorkoutExercise(name: 'Plank', muscle: 'Core', sets: 3, reps: 1, duration: 30),
        WorkoutExercise(name: 'Lunges', muscle: 'Legs', sets: 3, reps: 10),
      ],
      'Upper Body Strength': [
        WorkoutExercise(name: 'Bench Press', muscle: 'Chest', sets: 4, reps: 8, weight: 40),
        WorkoutExercise(name: 'Lat Pulldown', muscle: 'Back', sets: 3, reps: 10, weight: 30),
        WorkoutExercise(name: 'Shoulder Press', muscle: 'Shoulders', sets: 3, reps: 10, weight: 20),
        WorkoutExercise(name: 'Bicep Curls', muscle: 'Arms', sets: 3, reps: 12, weight: 10),
      ],
      'Leg Day': [
        WorkoutExercise(name: 'Barbell Squats', muscle: 'Legs', sets: 4, reps: 10, weight: 60),
        WorkoutExercise(name: 'Leg Press', muscle: 'Legs', sets: 3, reps: 12, weight: 80),
        WorkoutExercise(name: 'Leg Curls', muscle: 'Legs', sets: 3, reps: 12, weight: 30),
        WorkoutExercise(name: 'Calf Raises', muscle: 'Legs', sets: 4, reps: 15, weight: 20),
      ],
    };

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Choose Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: templates.keys.map((name) {
            return ListTile(
              title: Text(name),
              subtitle: Text('${templates[name]!.length} exercises'),
              trailing: Icon(Icons.arrow_forward),
              onTap: () {
                setState(() {
                  _currentWorkoutExercises = List.from(templates[name]!);
                });
                Navigator.pop(context);
                context.showSuccess('Template loaded!');
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/progress');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/profile');
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}