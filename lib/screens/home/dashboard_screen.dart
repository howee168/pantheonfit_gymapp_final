// lib/screens/home/dashboard_screen.dart - ENHANCED VERSION
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/workout_card.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/notification_status_widget.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../workout/active_workout_screen.dart';
import '../profile/notification_settings_screen.dart';
import '../../services/notification_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  UserModel? _userModel;
  List<WorkoutModel> _recentWorkouts = [];
  Map<String, dynamic> _todayStats = {};

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await _loadUserProfile(currentUser.uid);
        await _loadRecentWorkouts(currentUser.uid);
        await _calculateTodayStats(currentUser.uid);
      }
    } catch (e) {
      print('Error loading dashboard: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadUserProfile(String userId) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _userModel = UserModel.fromFirestore(doc);
        });
      }
    } catch (e) {
      print('Error loading user profile: $e');
    }
  }

  Future<void> _loadRecentWorkouts(String userId) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('workouts')
          .where('userId', isEqualTo: userId)
          .orderBy('completedAt', descending: true)
          .limit(5)
          .get();

      if (mounted) {
        setState(() {
          _recentWorkouts = snapshot.docs
              .map((doc) => WorkoutModel.fromFirestore(doc))
              .toList();
        });
        print('Loaded ${_recentWorkouts.length} recent workouts');
      }
    } catch (e) {
      print('Error loading recent workouts: $e');
      try {
        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: userId)
            .limit(5)
            .get();

        if (mounted) {
          List<WorkoutModel> workouts = snapshot.docs
              .map((doc) => WorkoutModel.fromFirestore(doc))
              .toList();
          workouts.sort((a, b) => b.completedAt.compareTo(a.completedAt));

          setState(() {
            _recentWorkouts = workouts;
          });
          print('Loaded ${_recentWorkouts.length} workouts (without index)');
        }
      } catch (e2) {
        print('Error loading workouts without index: $e2');
      }
    }
  }

  Future<void> _calculateTodayStats(String userId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(Duration(days: 1));

      QuerySnapshot? snapshot;
      try {
        snapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: userId)
            .where('completedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('completedAt', isLessThan: Timestamp.fromDate(endOfDay))
            .get();
      } catch (e) {
        print('Date query failed, using fallback: $e');
        snapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: userId)
            .get();
      }

      int todayWorkouts = 0;
      int todayCalories = 0;
      int todayDuration = 0;

      for (var doc in snapshot.docs) {
        var workout = WorkoutModel.fromFirestore(doc);
        final workoutDate = DateTime(
          workout.completedAt.year,
          workout.completedAt.month,
          workout.completedAt.day,
        );

        if (workoutDate == startOfDay) {
          todayWorkouts++;
          todayCalories += workout.caloriesBurned;
          todayDuration += workout.duration;
        }
      }

      // Get this month's stats
      final startOfMonth = DateTime(today.year, today.month, 1);
      int monthWorkouts = 0;

      try {
        QuerySnapshot monthSnapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: userId)
            .where('completedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
            .get();
        monthWorkouts = monthSnapshot.docs.length;
      } catch (e) {
        for (var doc in snapshot.docs) {
          var workout = WorkoutModel.fromFirestore(doc);
          if (workout.completedAt.isAfter(startOfMonth)) {
            monthWorkouts++;
          }
        }
      }

      if (mounted) {
        setState(() {
          _todayStats = {
            'todayWorkouts': todayWorkouts,
            'todayCalories': todayCalories,
            'todayDuration': todayDuration,
            'monthWorkouts': monthWorkouts,
          };
        });
      }
    } catch (e) {
      print('Error calculating today stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
          NotificationStatusWidget(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationSettingsScreen()),
            ),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(),
              SizedBox(height: 24),
              _buildStatsSection(),
              SizedBox(height: 24),
              _buildQuickActions(),
              SizedBox(height: 24),
              _buildRecentWorkouts(),
              SizedBox(height: 24),
              _buildMotivationalCard(),
            ],
          ),
        ),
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

  Widget _buildGreeting() {
    String greeting = _getGreeting();
    String userName = _userModel?.name ?? 'User';

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, $userName!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _getMotivationalMessage(),
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              Icons.fitness_center,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Progress',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/workout'),
                child: StatsCard(
                  title: 'Workouts',
                  value: '${_todayStats['todayWorkouts'] ?? 0}',
                  subtitle: 'Today',
                  icon: Icons.fitness_center,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/progress'),
                child: StatsCard(
                  title: 'Calories',
                  value: '${_todayStats['todayCalories'] ?? 0}',
                  subtitle: 'Burned today',
                  icon: Icons.local_fire_department,
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/progress'),
                child: StatsCard(
                  title: 'Duration',
                  value: '${_todayStats['todayDuration'] ?? 0}m',
                  subtitle: 'Today',
                  icon: Icons.timer,
                  color: Colors.green,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/progress'),
                child: StatsCard(
                  title: 'This Month',
                  value: '${_todayStats['monthWorkouts'] ?? 0}',
                  subtitle: 'Workouts',
                  icon: Icons.trending_up,
                  color: Colors.purple,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Start Workout',
                Icons.play_arrow,
                Colors.green,
                _startQuickWorkout,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Log Weight',
                Icons.monitor_weight,
                Colors.blue,
                _logWeight,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Test Notification',
                Icons.notifications,
                Colors.orange,
                _testNotification,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Notification Settings',
                Icons.settings,
                Colors.purple,
                _openNotificationSettings,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Workouts',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/progress');
              },
              child: Text('View All'),
            ),
          ],
        ),
        SizedBox(height: 16),
        if (_recentWorkouts.isEmpty)
          _buildEmptyWorkouts()
        else
          ..._recentWorkouts.take(3).map((workout) => Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: WorkoutCard(
              title: workout.name,
              duration: '${workout.duration} min',
              exercises: workout.exercises.length,
              difficulty: workout.difficulty,
              isCompleted: true,
              onTap: () => _showWorkoutDetails(workout),
            ),
          )).toList(),
      ],
    );
  }

  Widget _buildEmptyWorkouts() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.fitness_center, size: 48, color: Colors.grey[400]),
          SizedBox(height: 12),
          Text(
            'No workouts yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4),
          Text(
            'Start your first workout today!',
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/workout'),
            child: Text('Browse Workouts'),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalCard() {
    String message = _getMotivationalQuote();
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple, Colors.deepPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.format_quote, color: Colors.white, size: 32),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    
    // 4 AM to 11:59 AM - Good Morning
    if (hour >= 4 && hour < 12) {
      return 'Good Morning';
    }
    // 12 PM to 6 PM - Good Afternoon
    else if (hour >= 12 && hour < 18) {
      return 'Good Afternoon';
    }
    // 6:01 PM to 3:59 AM - Good Evening
    else {
      return 'Good Evening';
    }
  }

  String _getMotivationalMessage() {
    if (_todayStats['todayWorkouts'] != null && _todayStats['todayWorkouts'] > 0) {
      return 'Great job on today\'s workout!';
    }
    return 'Ready to crush your goals today?';
  }

  String _getMotivationalQuote() {
    final quotes = [
      'The only bad workout is the one that didn\'t happen.',
      'Your body can stand almost anything. It\'s your mind you have to convince.',
      'Progress, not perfection.',
      'Every workout counts.',
      'Stronger than yesterday.',
    ];
    return quotes[DateTime.now().day % quotes.length];
  }

  void _startQuickWorkout() {
    Navigator.pushNamed(context, '/workout');
  }

  void _startWorkout(String name, String category, List<WorkoutExercise> exercises) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(
          workoutName: name,
          exercises: exercises,
        ),
      ),
    ).then((_) => _loadDashboardData());
  }

  List<WorkoutExercise> _getFullBodyExercises() {
    return [
      WorkoutExercise(name: 'Push Ups', muscle: 'Chest', sets: 3, reps: 12),
      WorkoutExercise(name: 'Bodyweight Squats', muscle: 'Legs', sets: 3, reps: 15),
      WorkoutExercise(name: 'Plank Hold', muscle: 'Core', sets: 3, reps: 1, duration: 30),
      WorkoutExercise(name: 'Lunges', muscle: 'Legs', sets: 3, reps: 10),
      WorkoutExercise(name: 'Dumbbell Rows', muscle: 'Back', sets: 3, reps: 12),
    ];
  }

  List<WorkoutExercise> _getUpperBodyExercises() {
    return [
      WorkoutExercise(name: 'Push Ups', muscle: 'Chest', sets: 4, reps: 12),
      WorkoutExercise(name: 'Dumbbell Press', muscle: 'Shoulders', sets: 3, reps: 10, weight: 15),
      WorkoutExercise(name: 'Bicep Curls', muscle: 'Arms', sets: 3, reps: 12, weight: 10),
      WorkoutExercise(name: 'Tricep Dips', muscle: 'Arms', sets: 3, reps: 10),
    ];
  }

  List<WorkoutExercise> _getLowerBodyExercises() {
    return [
      WorkoutExercise(name: 'Squats', muscle: 'Legs', sets: 4, reps: 15),
      WorkoutExercise(name: 'Lunges', muscle: 'Legs', sets: 3, reps: 12),
      WorkoutExercise(name: 'Leg Press', muscle: 'Legs', sets: 3, reps: 12, weight: 80),
      WorkoutExercise(name: 'Calf Raises', muscle: 'Legs', sets: 3, reps: 15),
    ];
  }

  void _logWeight() {
    final weightController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log Weight'),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Weight (kg)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              double? weight = double.tryParse(weightController.text);
              if (weight != null && weight > 0 && _userModel != null) {
                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(_userModel!.id)
                      .update({
                    'weight': weight,
                    'lastUpdated': FieldValue.serverTimestamp()
                  });

                  await FirebaseFirestore.instance.collection('progress').add({
                    'userId': _userModel!.id,
                    'weight': weight,
                    'date': FieldValue.serverTimestamp(),
                    'type': 'weight',
                  });

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Weight logged successfully!')),
                  );
                  _loadDashboardData();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error logging weight: $e')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter a valid weight')),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showWorkoutDetails(WorkoutModel workout) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(workout.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Duration: ${workout.duration} minutes'),
              Text('Calories: ${workout.caloriesBurned}'),
              Text('Difficulty: ${workout.difficulty}'),
              Text('Exercises: ${workout.exercises.length}'),
              SizedBox(height: 12),
              Text('Exercise List:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...workout.exercises.map((ex) => Padding(
                padding: EdgeInsets.only(left: 8, top: 4),
                child: Text('• ${ex.name} - ${ex.sets}x${ex.reps}'),
              )).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _testNotification() async {
    try {
      await NotificationService().showInstantNotification(
        title: 'Test Notification! 🎉',
        body: 'This is a test notification from PantheonFit. Your notification system is working perfectly!',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test notification sent!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sending notification: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _openNotificationSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotificationSettingsScreen()),
    );
  }

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushNamed(context, '/workout');
        break;
      case 2:
        Navigator.pushNamed(context, '/progress');
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }
}