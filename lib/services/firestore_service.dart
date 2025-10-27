// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users Collection
  CollectionReference get usersCollection => _db.collection('users');

  // Workouts Collection
  CollectionReference get workoutsCollection => _db.collection('workouts');

  // Progress Collection
  CollectionReference get progressCollection => _db.collection('progress');

  // ==================== User Operations ====================

  // Create or update user
  Future<void> saveUser(UserModel user) async {
    try {
      await usersCollection.doc(user.id).set(
        user.toMap(),
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  // Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await usersCollection.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Stream user data
  Stream<UserModel?> streamUser(String userId) {
    return usersCollection.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    });
  }

  // Update user stats
  Future<void> updateUserStats(String userId, {
    int? workoutStreak,
    int? totalWorkouts,
    double? totalCaloriesBurned,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      if (workoutStreak != null) updates['workoutStreak'] = workoutStreak;
      if (totalWorkouts != null) updates['totalWorkouts'] = totalWorkouts;
      if (totalCaloriesBurned != null) updates['totalCaloriesBurned'] = totalCaloriesBurned;

      await usersCollection.doc(userId).update(updates);
    } catch (e) {
      throw Exception('Failed to update user stats: $e');
    }
  }

  // ==================== Workout Operations ====================

  // Save workout
  Future<String> saveWorkout(WorkoutModel workout) async {
    try {
      final doc = await workoutsCollection.add(workout.toMap());

      // Update user stats
      await updateUserStats(
        workout.userId,
        totalWorkouts: FieldValue.increment(1) as int?,
        totalCaloriesBurned: FieldValue.increment(workout.caloriesBurned) as double?,
      );

      return doc.id;
    } catch (e) {
      throw Exception('Failed to save workout: $e');
    }
  }

  // Get workouts for user
  Future<List<WorkoutModel>> getUserWorkouts(String userId, {int limit = 20}) async {
    try {
      final query = await workoutsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();

      return query.docs.map((doc) => WorkoutModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get workouts: $e');
    }
  }

  // Stream workouts for user
  Stream<List<WorkoutModel>> streamUserWorkouts(String userId) {
    return workoutsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('completedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => WorkoutModel.fromFirestore(doc)).toList());
  }

  // Get workouts by date range
  Future<List<WorkoutModel>> getWorkoutsByDateRange(
      String userId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    try {
      final query = await workoutsCollection
          .where('userId', isEqualTo: userId)
          .where('completedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('completedAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('completedAt', descending: true)
          .get();

      return query.docs.map((doc) => WorkoutModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get workouts by date range: $e');
    }
  }

  // Delete workout
  Future<void> deleteWorkout(String workoutId, String userId) async {
    try {
      // Get workout details first
      final doc = await workoutsCollection.doc(workoutId).get();
      if (!doc.exists) throw Exception('Workout not found');

      final workout = WorkoutModel.fromFirestore(doc);

      // Delete workout
      await workoutsCollection.doc(workoutId).delete();

      // Update user stats
      await updateUserStats(
        userId,
        totalWorkouts: FieldValue.increment(-1) as int?,
        totalCaloriesBurned: FieldValue.increment(-workout.caloriesBurned) as double?,
      );
    } catch (e) {
      throw Exception('Failed to delete workout: $e');
    }
  }

  // ==================== Progress Operations ====================

  // Save progress entry
  Future<void> saveProgress(String userId, Map<String, dynamic> progressData) async {
    try {
      await progressCollection.add({
        'userId': userId,
        'date': FieldValue.serverTimestamp(),
        ...progressData,
      });
    } catch (e) {
      throw Exception('Failed to save progress: $e');
    }
  }

  // Get progress data
  Future<List<Map<String, dynamic>>> getProgressData(String userId, {int days = 30}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));

      final query = await progressCollection
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('date', descending: true)
          .get();

      return query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get progress data: $e');
    }
  }

  // ==================== Analytics Operations ====================

  // Get workout statistics
  Future<Map<String, dynamic>> getWorkoutStats(String userId, {int days = 30}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final workouts = await getWorkoutsByDateRange(userId, startDate, DateTime.now());

      int totalWorkouts = workouts.length;
      int totalDuration = 0;
      int totalCalories = 0;
      Map<String, int> categoryCount = {};

      for (var workout in workouts) {
        totalDuration += workout.duration;
        totalCalories += workout.caloriesBurned;
        categoryCount[workout.category] = (categoryCount[workout.category] ?? 0) + 1;
      }

      // Calculate streak
      int currentStreak = _calculateStreak(workouts);

      return {
        'totalWorkouts': totalWorkouts,
        'totalDuration': totalDuration,
        'totalCalories': totalCalories,
        'averageDuration': totalWorkouts > 0 ? (totalDuration / totalWorkouts).round() : 0,
        'averageCalories': totalWorkouts > 0 ? (totalCalories / totalWorkouts).round() : 0,
        'currentStreak': currentStreak,
        'categoryBreakdown': categoryCount,
        'periodDays': days,
      };
    } catch (e) {
      throw Exception('Failed to get workout stats: $e');
    }
  }

  // Calculate workout streak
  int _calculateStreak(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) return 0;

    workouts.sort((a, b) => b.completedAt.compareTo(a.completedAt));

    int streak = 0;
    DateTime? lastDate;

    for (var workout in workouts) {
      final workoutDate = DateTime(
        workout.completedAt.year,
        workout.completedAt.month,
        workout.completedAt.day,
      );

      if (lastDate == null) {
        // First workout
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);

        if (workoutDate == todayDate ||
            workoutDate == todayDate.subtract(Duration(days: 1))) {
          streak = 1;
          lastDate = workoutDate;
        } else {
          break; // Streak is broken
        }
      } else {
        final difference = lastDate.difference(workoutDate).inDays;

        if (difference == 1) {
          streak++;
          lastDate = workoutDate;
        } else if (difference == 0) {
          // Same day, continue
          continue;
        } else {
          break; // Streak is broken
        }
      }
    }

    return streak;
  }
}