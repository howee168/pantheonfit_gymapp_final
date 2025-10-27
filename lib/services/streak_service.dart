// lib/services/streak_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class StreakService {
  StreakService._internal();
  static final StreakService _instance = StreakService._internal();
  factory StreakService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Updates the user's daily app usage streak.
  ///
  /// Rules:
  /// - If lastActiveDate is today: no change
  /// - If lastActiveDate is yesterday: increment dailyStreak
  /// - Otherwise: reset dailyStreak to 1
  /// - Always updates longestDailyStreak if beaten
  Future<void> updateDailyStreak(String userId) async {
    final userRef = _db.collection('users').doc(userId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;

      final Timestamp? lastActiveTs = data['lastActiveDate'] as Timestamp?;
      final DateTime today = DateTime.now();
      final DateTime todayDate = DateTime(today.year, today.month, today.day);

      DateTime? lastActiveDate = lastActiveTs?.toDate();
      if (lastActiveDate != null) {
        lastActiveDate = DateTime(
          lastActiveDate.year,
          lastActiveDate.month,
          lastActiveDate.day,
        );
      }

      int dailyStreak = (data['dailyStreak'] ?? 0) is int
          ? (data['dailyStreak'] as int)
          : int.tryParse('${data['dailyStreak']}') ?? 0;
      int longestDailyStreak = (data['longestDailyStreak'] ?? 0) is int
          ? (data['longestDailyStreak'] as int)
          : int.tryParse('${data['longestDailyStreak']}') ?? 0;

      // Determine new streak
      if (lastActiveDate == todayDate) {
        // Already recorded today; nothing to do
        return;
      } else if (lastActiveDate == todayDate.subtract(const Duration(days: 1))) {
        dailyStreak += 1;
      } else {
        dailyStreak = 1;
      }

      if (dailyStreak > longestDailyStreak) {
        longestDailyStreak = dailyStreak;
      }

      transaction.update(userRef, {
        'dailyStreak': dailyStreak,
        'longestDailyStreak': longestDailyStreak,
        'lastActiveDate': Timestamp.fromDate(todayDate),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    });
  }
}
