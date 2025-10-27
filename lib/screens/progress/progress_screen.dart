// lib/screens/progress/progress_screen.dart - COMPLETE FIXED VERSION
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../models/workout_model.dart';

class ProgressScreen extends StatefulWidget {
  @override
  _ProgressScreenState createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 2;
  String _selectedTimeRange = '30';
  bool _isLoading = true;

  List<WorkoutModel> _workouts = [];
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await _loadWorkouts(currentUser.uid);
        await _calculateStats();
      }
    } catch (e) {
      print('Error loading data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading progress: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadWorkouts(String userId) async {
    try {
      final days = int.parse(_selectedTimeRange);
      final startDate = DateTime.now().subtract(Duration(days: days));

      print('Loading workouts for user: $userId');
      print('Date range: Last $days days');

      QuerySnapshot? snapshot;

      try {
        snapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: userId)
            .where('completedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
            .orderBy('completedAt', descending: true)
            .get();
        print('Loaded with date filter: ${snapshot.docs.length} workouts');
      } catch (e) {
        print('Date filter failed, trying without orderBy: $e');

        try {
          snapshot = await FirebaseFirestore.instance
              .collection('workouts')
              .where('userId', isEqualTo: userId)
              .where('completedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
              .get();
          print('Loaded without orderBy: ${snapshot.docs.length} workouts');
        } catch (e2) {
          print('Date filter completely failed, loading all user workouts: $e2');

          snapshot = await FirebaseFirestore.instance
              .collection('workouts')
              .where('userId', isEqualTo: userId)
              .get();
          print('Loaded all workouts: ${snapshot.docs.length} workouts');
        }
      }

      if (snapshot != null) {
        List<WorkoutModel> allWorkouts = snapshot.docs
            .map((doc) => WorkoutModel.fromFirestore(doc))
            .toList();

        List<WorkoutModel> filteredWorkouts = allWorkouts.where((workout) {
          return workout.completedAt.isAfter(startDate);
        }).toList();

        filteredWorkouts.sort((a, b) => b.completedAt.compareTo(a.completedAt));

        if (mounted) {
          setState(() {
            _workouts = filteredWorkouts;
          });
          print('Final workouts count: ${_workouts.length}');
        }
      }
    } catch (e) {
      print('Error loading workouts: $e');
      if (mounted) {
        setState(() {
          _workouts = [];
        });
      }
    }
  }

  Future<void> _calculateStats() async {
    if (_workouts.isEmpty) {
      setState(() {
        _stats = {
          'totalWorkouts': 0,
          'totalDuration': 0,
          'totalCalories': 0,
          'avgDuration': 0,
          'avgCalories': 0,
          'streak': 0,
          'categoryBreakdown': {},
        };
      });
      return;
    }

    int totalDuration = 0;
    int totalCalories = 0;
    Map<String, int> categoryCount = {};

    for (var workout in _workouts) {
      totalDuration += workout.duration;
      totalCalories += workout.caloriesBurned;
      categoryCount[workout.category] = (categoryCount[workout.category] ?? 0) + 1;
    }

    int streak = _calculateStreak(_workouts);

    setState(() {
      _stats = {
        'totalWorkouts': _workouts.length,
        'totalDuration': totalDuration,
        'totalCalories': totalCalories,
        'avgDuration': (_workouts.length > 0 ? totalDuration / _workouts.length : 0).round(),
        'avgCalories': (_workouts.length > 0 ? totalCalories / _workouts.length : 0).round(),
        'streak': streak,
        'categoryBreakdown': categoryCount,
      };
    });
  }

  int _calculateStreak(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) return 0;

    List<WorkoutModel> sortedWorkouts = List.from(workouts);
    sortedWorkouts.sort((a, b) => b.completedAt.compareTo(a.completedAt));

    int streak = 0;
    DateTime? lastDate;

    for (var workout in sortedWorkouts) {
      final workoutDate = DateTime(
        workout.completedAt.year,
        workout.completedAt.month,
        workout.completedAt.day,
      );

      if (lastDate == null) {
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);

        if (workoutDate == todayDate || workoutDate == todayDate.subtract(Duration(days: 1))) {
          streak = 1;
          lastDate = workoutDate;
        } else {
          break;
        }
      } else {
        final difference = lastDate.difference(workoutDate).inDays;
        if (difference == 1) {
          streak++;
          lastDate = workoutDate;
        } else if (difference == 0) {
          continue;
        } else {
          break;
        }
      }
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Progress'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedTimeRange = value;
              });
              _loadData();
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: '7', child: Text('Last 7 days')),
              PopupMenuItem(value: '30', child: Text('Last 30 days')),
              PopupMenuItem(value: '90', child: Text('Last 3 months')),
              PopupMenuItem(value: '365', child: Text('Last year')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
          unselectedLabelColor: (Theme.of(context).appBarTheme.foregroundColor ?? Colors.white).withOpacity(0.6),
          indicatorColor: Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
          tabs: [
            Tab(text: 'Overview'),
            Tab(text: 'Workouts'),
            Tab(text: 'Statistics'),
          ],
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(),
            _buildWorkoutsTab(),
            _buildStatisticsTab(),
          ],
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

  Widget _buildOverviewTab() {
    if (_workouts.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last ${_selectedTimeRange} Days',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 16),
          _buildStatsCards(),
          SizedBox(height: 24),
          _buildWeeklyActivity(),
          SizedBox(height: 24),
          _buildCategoryBreakdown(),
        ],
      ),
    );
  }

  Widget _buildWorkoutsTab() {
    if (_workouts.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: _workouts.length,
      itemBuilder: (context, index) {
        final workout = _workouts[index];
        return _buildWorkoutCard(workout);
      },
    );
  }

  Widget _buildStatisticsTab() {
    if (_workouts.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatCard(
            'Total Workouts',
            _stats['totalWorkouts'].toString(),
            Icons.fitness_center,
            Colors.blue,
          ),
          SizedBox(height: 12),
          _buildStatCard(
            'Total Duration',
            '${_stats['totalDuration']} min',
            Icons.timer,
            Colors.green,
          ),
          SizedBox(height: 12),
          _buildStatCard(
            'Total Calories',
            '${_stats['totalCalories']} cal',
            Icons.local_fire_department,
            Colors.orange,
          ),
          SizedBox(height: 12),
          _buildStatCard(
            'Current Streak',
            '${_stats['streak']} days',
            Icons.trending_up,
            Colors.purple,
          ),
          SizedBox(height: 24),
          Text(
            'Averages',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 12),
          _buildStatCard(
            'Avg Duration per Workout',
            '${_stats['avgDuration']} min',
            Icons.timer_outlined,
            Colors.teal,
          ),
          SizedBox(height: 12),
          _buildStatCard(
            'Avg Calories per Workout',
            '${_stats['avgCalories']} cal',
            Icons.whatshot,
            Colors.deepOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center,
              size: 80,
              color: Theme.of(context).iconTheme.color?.withOpacity(0.3),
            ),
            SizedBox(height: 16),
            Text(
              'No workouts yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 8),
            Text(
              'Start working out to see your progress!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/workout');
              },
              child: Text('Start Workout'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMiniStatCard(
                'Workouts',
                _stats['totalWorkouts'].toString(),
                Icons.fitness_center,
                Colors.blue,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildMiniStatCard(
                'Calories',
                _stats['totalCalories'].toString(),
                Icons.local_fire_department,
                Colors.orange,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMiniStatCard(
                'Duration',
                '${_stats['totalDuration']} min',
                Icons.timer,
                Colors.green,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildMiniStatCard(
                'Streak',
                '${_stats['streak']} days',
                Icons.trending_up,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniStatCard(String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? color.withOpacity(0.15)
            : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? color.withOpacity(0.3)
              : color.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyActivity() {
    Map<int, int> weekdayCount = {};
    for (var workout in _workouts) {
      int weekday = workout.completedAt.weekday;
      weekdayCount[weekday] = (weekdayCount[weekday] ?? 0) + 1;
    }

    int maxCount = weekdayCount.values.isEmpty ? 1 : weekdayCount.values.reduce((a, b) => a > b ? a : b);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Activity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                int weekday = index + 1;
                int count = weekdayCount[weekday] ?? 0;
                double height = maxCount > 0 ? (count / maxCount) * 100 : 0;

                return Column(
                  children: [
                    Container(
                      width: 30,
                      height: height > 0 ? height : 10,
                      decoration: BoxDecoration(
                        color: count > 0
                            ? Theme.of(context).primaryColor.withOpacity(0.8)
                            : (isDark ? Colors.grey[700] : Colors.grey[300]),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    Map<String, int> breakdown = _stats['categoryBreakdown'] ?? {};
    if (breakdown.isEmpty) return Container();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workout Categories',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            ...breakdown.entries.map((entry) {
              double percentage = (entry.value / _workouts.length) * 100;
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${entry.value} workouts (${percentage.toStringAsFixed(1)}%)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutCard(WorkoutModel workout) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    workout.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.check, color: Colors.green, size: 20),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Theme.of(context).iconTheme.color),
                SizedBox(width: 8),
                Text(
                  _formatDate(workout.completedAt),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(width: 16),
                Icon(Icons.fitness_center, size: 16, color: Theme.of(context).iconTheme.color),
                SizedBox(width: 8),
                Text(
                  '${workout.exercises.length} exercises',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWorkoutStat('Duration', '${workout.duration} min', Icons.timer),
                _buildWorkoutStat('Calories', '${workout.caloriesBurned}', Icons.local_fire_department),
                _buildWorkoutStat('Category', workout.category, Icons.category),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).primaryColor),
        SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/workout');
        break;
      case 2:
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