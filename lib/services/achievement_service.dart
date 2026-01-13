// FILE: lib/services/achievement_service.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/badge_model.dart';
import '../data/badges_data.dart';
import '../screens/widgets/badge_unlock_modal.dart';
import '../screens/widgets/points_celebration_modal.dart';

class AchievementService {
  static final AchievementService _instance = AchievementService._internal();
  factory AchievementService() => _instance;
  AchievementService._internal();

  // Keys for SharedPreferences
  static const String _keyTotalPoints = 'total_points';
  static const String _keyUserBadges = 'user_badges';
  static const String _keyQuizCount = 'quiz_count';
  static const String _keyTestCount = 'test_count';
  static const String _keyChapterCount = 'chapter_count';
  static const String _keyLastStudyDate = 'last_study_date';
  static const String _keyStudyStreak = 'study_streak';

  // Initialize user badges
  Future<Achievement> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    
    final totalPoints = prefs.getInt(_keyTotalPoints) ?? 0;
    final level = getLevelFromPoints(totalPoints);
    
    // Load user badges or initialize
    List<UserBadge> userBadges;
    final badgesJson = prefs.getString(_keyUserBadges);
    
    if (badgesJson != null) {
      final List<dynamic> badgesList = json.decode(badgesJson);
      userBadges = badgesList.map((b) => UserBadge(
        badgeId: b['badgeId'],
        earned: b['earned'],
        progress: b['progress'],
        target: b['target'],
        earnedAt: b['earnedAt'] != null ? DateTime.parse(b['earnedAt']) : null,
      )).toList();
    } else {
      // Initialize all badges as not earned
      userBadges = ALL_BADGES.map((badge) => UserBadge(
        badgeId: badge.id,
        earned: false,
        progress: 0,
        target: badge.targetProgress,
      )).toList();
      await _saveUserBadges(userBadges);
    }
    
    final earnedCount = userBadges.where((b) => b.earned).length;
    
    return Achievement(
      totalPoints: totalPoints,
      totalBadges: earnedCount,
      level: level,
      badges: userBadges,
    );
  }

  // Award points and show modal
  Future<void> awardPoints(int points, BuildContext context, {String message = 'Great Job!'}) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPoints = prefs.getInt(_keyTotalPoints) ?? 0;
    final newPoints = currentPoints + points;
    await prefs.setInt(_keyTotalPoints, newPoints);
    
    // Show points celebration modal
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PointsCelebrationModal(
          points: points,
          isOpen: true,
          onClose: () => Navigator.pop(context),
          message: message,
        ),
      );
    }
    
    // Check for level up
    await _checkLevelUp(currentPoints, newPoints, context);
  }

  // Track quiz completion
  Future<void> trackQuizCompletion(int score, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final quizCount = (prefs.getInt(_keyQuizCount) ?? 0) + 1;
    await prefs.setInt(_keyQuizCount, quizCount);
    
    // Update study streak
    await _updateStudyStreak();
    
    // Check and award badges
    await _checkAndAwardBadge('quiz_beginner', 1, quizCount, context);
    await _checkAndAwardBadge('quiz_master', 10, quizCount, context);
    
    if (score == 100) {
      await _checkAndAwardBadge('perfect_score', 1, 1, context);
    }
  }

  // Track test completion
  Future<void> trackTestCompletion(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final testCount = (prefs.getInt(_keyTestCount) ?? 0) + 1;
    await prefs.setInt(_keyTestCount, testCount);
    
    await _checkAndAwardBadge('test_taker', 1, testCount, context);
    await _checkAndAwardBadge('test_champion', 20, testCount, context);
  }

  // Track chapter completion
  Future<void> trackChapterCompletion(String subject, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'chapter_count_$subject';
    final count = (prefs.getInt(key) ?? 0) + 1;
    await prefs.setInt(key, count);
    
    await _checkAndAwardBadge('first_steps', 1, count, context);
    
    // Subject-specific mastery
    if (subject.toLowerCase() == 'science') {
      await _checkAndAwardBadge('science_expert', 10, count, context);
    } else if (subject.toLowerCase() == 'math') {
      await _checkAndAwardBadge('math_genius', 10, count, context);
    } else if (subject.toLowerCase() == 'english') {
      await _checkAndAwardBadge('english_scholar', 10, count, context);
    }
  }

  // Private helper methods
  Future<void> _checkAndAwardBadge(String badgeId, int target, int currentProgress, BuildContext context) async {
    final achievement = await getAchievements();
    final userBadge = achievement.badges.firstWhere((b) => b.badgeId == badgeId);
    
    if (!userBadge.earned && currentProgress >= target) {
      // Award the badge
      final updatedBadge = userBadge.copyWith(
        earned: true,
        progress: target,
        earnedAt: DateTime.now(),
      );
      
      final updatedBadges = achievement.badges.map((b) {
        return b.badgeId == badgeId ? updatedBadge : b;
      }).toList();
      
      await _saveUserBadges(updatedBadges);
      
      // Award points for the badge
      final badge = getBadgeById(badgeId);
      if (badge != null) {
        final prefs = await SharedPreferences.getInstance();
        final currentPoints = prefs.getInt(_keyTotalPoints) ?? 0;
        await prefs.setInt(_keyTotalPoints, currentPoints + badge.points);
        
        // Show badge unlock modal
        if (context.mounted) {
          await Future.delayed(const Duration(milliseconds: 500));
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => BadgeUnlockModal(
              badge: badge,
              userBadge: updatedBadge,
              isOpen: true,
              onClose: () => Navigator.pop(context),
            ),
          );
        }
      }
    }
  }

  Future<void> _updateStudyStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final lastStudyStr = prefs.getString(_keyLastStudyDate);
    
    if (lastStudyStr != null) {
      final lastStudy = DateTime.parse(lastStudyStr);
      final difference = today.difference(lastStudy).inDays;
      
      if (difference == 1) {
        // Consecutive day
        final streak = (prefs.getInt(_keyStudyStreak) ?? 0) + 1;
        await prefs.setInt(_keyStudyStreak, streak);
      } else if (difference > 1) {
        // Streak broken
        await prefs.setInt(_keyStudyStreak, 1);
      }
    } else {
      // First time
      await prefs.setInt(_keyStudyStreak, 1);
    }
    
    await prefs.setString(_keyLastStudyDate, today.toIso8601String());
  }

  Future<void> _checkLevelUp(int oldPoints, int newPoints, BuildContext context) async {
    final oldLevel = getLevelFromPoints(oldPoints);
    final newLevel = getLevelFromPoints(newPoints);
    
    if (newLevel > oldLevel) {
      // Level up! Show celebration
      if (context.mounted) {
        final levelInfo = getLevelInfo(newLevel);
        await Future.delayed(const Duration(milliseconds: 1500));
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    levelInfo.icon,
                    style: const TextStyle(fontSize: 60),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Level Up!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You reached Level $newLevel',
                    style: const TextStyle(fontSize: 16),
                  ),
                  Text(
                    levelInfo.name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(int.parse(levelInfo.color.replaceFirst('#', '0xFF'))),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3E68FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text('Continue', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _saveUserBadges(List<UserBadge> badges) async {
    final prefs = await SharedPreferences.getInstance();
    final badgesJson = json.encode(badges.map((b) => {
      'badgeId': b.badgeId,
      'earned': b.earned,
      'progress': b.progress,
      'target': b.target,
      'earnedAt': b.earnedAt?.toIso8601String(),
    }).toList());
    await prefs.setString(_keyUserBadges, badgesJson);
  }

  // Reset achievements (for testing)
  Future<void> resetAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
