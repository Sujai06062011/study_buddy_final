// FILE: lib/data/badges_data.dart

import '../models/badge_model.dart';

// Level System
final List<LevelInfo> LEVELS = [
  LevelInfo(level: 1, name: 'Beginner', pointsRequired: 0, icon: '🌱', color: '#10B981'),
  LevelInfo(level: 2, name: 'Explorer', pointsRequired: 100, icon: '🔍', color: '#3B82F6'),
  LevelInfo(level: 3, name: 'Learner', pointsRequired: 250, icon: '📚', color: '#8B5CF6'),
  LevelInfo(level: 4, name: 'Scholar', pointsRequired: 500, icon: '🎓', color: '#F59E0B'),
  LevelInfo(level: 5, name: 'Expert', pointsRequired: 1000, icon: '⭐', color: '#EF4444'),
  LevelInfo(level: 6, name: 'Master', pointsRequired: 2000, icon: '👑', color: '#EC4899'),
  LevelInfo(level: 7, name: 'Legend', pointsRequired: 5000, icon: '🏆', color: '#FFD700'),
];

// All Available Badges
final List<Badge> ALL_BADGES = [
  // Milestone Badges
  Badge(
    id: 'first_steps',
    name: 'First Steps',
    description: 'Complete your first chapter',
    icon: '🌱',
    category: 'milestone',
    points: 10,
    color: '#10B981',
    targetProgress: 1,
  ),
  Badge(
    id: 'quiz_beginner',
    name: 'Quiz Beginner',
    description: 'Complete your first quiz',
    icon: '📝',
    category: 'milestone',
    points: 10,
    color: '#3B82F6',
    targetProgress: 1,
  ),
  Badge(
    id: 'week_warrior',
    name: 'Week Warrior',
    description: 'Study for 7 consecutive days',
    icon: '🔥',
    category: 'milestone',
    points: 50,
    color: '#F59E0B',
    targetProgress: 7,
  ),
  Badge(
    id: 'test_taker',
    name: 'Test Taker',
    description: 'Complete your first test',
    icon: '✅',
    category: 'milestone',
    points: 20,
    color: '#10B981',
    targetProgress: 1,
  ),

  // Achievement Badges
  Badge(
    id: 'perfect_score',
    name: 'Perfect Score',
    description: 'Score 100% in any quiz',
    icon: '💯',
    category: 'achievement',
    points: 50,
    color: '#FFD700',
    targetProgress: 1,
  ),
  Badge(
    id: 'speed_demon',
    name: 'Speed Demon',
    description: 'Complete a quiz in under 5 minutes',
    icon: '⚡',
    category: 'achievement',
    points: 30,
    color: '#F59E0B',
    targetProgress: 1,
  ),
  Badge(
    id: 'consistency_king',
    name: 'Consistency King',
    description: 'Study 30 days in a row',
    icon: '👑',
    category: 'achievement',
    points: 100,
    color: '#8B5CF6',
    targetProgress: 30,
  ),
  Badge(
    id: 'quiz_master',
    name: 'Quiz Master',
    description: 'Complete 10 quizzes',
    icon: '🎯',
    category: 'achievement',
    points: 80,
    color: '#3B82F6',
    targetProgress: 10,
  ),

  // Mastery Badges
  Badge(
    id: 'science_expert',
    name: 'Science Expert',
    description: 'Complete all Science chapters',
    icon: '🔬',
    category: 'mastery',
    points: 150,
    color: '#10B981',
    targetProgress: 10,
  ),
  Badge(
    id: 'math_genius',
    name: 'Math Genius',
    description: 'Complete all Math chapters',
    icon: '🧮',
    category: 'mastery',
    points: 150,
    color: '#3B82F6',
    targetProgress: 10,
  ),
  Badge(
    id: 'english_scholar',
    name: 'English Scholar',
    description: 'Complete all English chapters',
    icon: '📖',
    category: 'mastery',
    points: 150,
    color: '#F59E0B',
    targetProgress: 10,
  ),
  Badge(
    id: 'test_champion',
    name: 'Test Champion',
    description: 'Complete 20 tests',
    icon: '🏆',
    category: 'mastery',
    points: 200,
    color: '#FFD700',
    targetProgress: 20,
  ),
];

// Helper Functions
LevelInfo getLevelInfo(int level) {
  if (level >= LEVELS.length) {
    return LEVELS.last;
  }
  return LEVELS[level - 1];
}

int getLevelFromPoints(int points) {
  for (int i = LEVELS.length - 1; i >= 0; i--) {
    if (points >= LEVELS[i].pointsRequired) {
      return LEVELS[i].level;
    }
  }
  return 1;
}

LevelInfo? getNextLevelInfo(int currentLevel) {
  if (currentLevel >= LEVELS.length) return null;
  return LEVELS[currentLevel];
}

int getPointsToNextLevel(int currentPoints, int currentLevel) {
  final nextLevel = getNextLevelInfo(currentLevel);
  if (nextLevel == null) return 0;
  return nextLevel.pointsRequired - currentPoints;
}

double getProgressPercentToNextLevel(int currentPoints, int currentLevel) {
  final nextLevel = getNextLevelInfo(currentLevel);
  if (nextLevel == null) return 100.0;
  
  final currentLevelInfo = getLevelInfo(currentLevel);
  final pointsInCurrentLevel = currentPoints - currentLevelInfo.pointsRequired;
  final pointsNeededForNextLevel = nextLevel.pointsRequired - currentLevelInfo.pointsRequired;
  
  if (pointsNeededForNextLevel <= 0) return 100.0;
  return (pointsInCurrentLevel / pointsNeededForNextLevel) * 100;
}

List<Badge> getBadgesByCategory(String category) {
  return ALL_BADGES.where((badge) => badge.category == category).toList();
}

Badge? getBadgeById(String id) {
  try {
    return ALL_BADGES.firstWhere((badge) => badge.id == id);
  } catch (e) {
    return null;
  }
}
