// FILE: lib/models/badge_model.dart

class Badge {
  final String id;
  final String name;
  final String description;
  final String icon; // Emoji
  final String category; // 'milestone', 'achievement', 'mastery'
  final int points;
  final String color; // Hex color string
  final int targetProgress;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.points,
    required this.color,
    required this.targetProgress,
  });
}

class UserBadge {
  final String badgeId;
  final bool earned;
  final int progress;
  final int target;
  final DateTime? earnedAt;

  UserBadge({
    required this.badgeId,
    required this.earned,
    required this.progress,
    required this.target,
    this.earnedAt,
  });

  UserBadge copyWith({
    bool? earned,
    int? progress,
    DateTime? earnedAt,
  }) {
    return UserBadge(
      badgeId: badgeId,
      earned: earned ?? this.earned,
      progress: progress ?? this.progress,
      target: target,
      earnedAt: earnedAt ?? this.earnedAt,
    );
  }
}

class LevelInfo {
  final int level;
  final String name;
  final int pointsRequired;
  final String icon;
  final String color;

  LevelInfo({
    required this.level,
    required this.name,
    required this.pointsRequired,
    required this.icon,
    required this.color,
  });
}

class Achievement {
  final int totalPoints;
  final int totalBadges;
  final int level;
  final List<UserBadge> badges;

  Achievement({
    required this.totalPoints,
    required this.totalBadges,
    required this.level,
    required this.badges,
  });

  Achievement copyWith({
    int? totalPoints,
    int? totalBadges,
    int? level,
    List<UserBadge>? badges,
  }) {
    return Achievement(
      totalPoints: totalPoints ?? this.totalPoints,
      totalBadges: totalBadges ?? this.totalBadges,
      level: level ?? this.level,
      badges: badges ?? this.badges,
    );
  }
}
