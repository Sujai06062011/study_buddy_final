// FILE: lib/screens/widgets/badge_progress_widget.dart

import 'package:flutter/material.dart';
import '../../data/badges_data.dart';

class BadgeProgressWidget extends StatelessWidget {
  final int points;
  final int level;

  const BadgeProgressWidget({
    Key? key,
    required this.points,
    required this.level,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentLevelInfo = getLevelInfo(level);
    final nextLevel = getNextLevelInfo(level);
    final progressPercent = getProgressPercentToNextLevel(points, level);
    final pointsToNext = getPointsToNextLevel(points, level);
    final isMaxLevel = level >= LEVELS.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Level Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(int.parse(currentLevelInfo.color.replaceFirst('#', '0xFF'))),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        currentLevelInfo.icon,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Level',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                        ),
                      ),
                      Text(
                        'Level $level • ${currentLevelInfo.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF222222),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Total Points',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF666666),
                    ),
                  ),
                  Text(
                    '$points',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E68FF),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Progress Bar
          if (!isMaxLevel) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress to Level ${nextLevel?.level}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                  ),
                ),
                Text(
                  '${progressPercent.toInt()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3E68FF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOut,
                tween: Tween<double>(begin: 0, end: progressPercent / 100),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  backgroundColor: Colors.white.withOpacity(0.6),
                  minHeight: 12,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF3E68FF),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Color(0xFF3E68FF)),
                    const SizedBox(width: 4),
                    Text(
                      '$points / ${nextLevel?.pointsRequired} points',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
                Text(
                  '$pointsToNext points to go',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3E68FF),
                  ),
                ),
              ],
            ),
          ],

          // Max Level Reached
          if (isMaxLevel) ...[
            const SizedBox(height: 12),
            const Text(
              '🎉 Maximum Level Reached! 🎉',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF00C2A8),
              ),
            ),
            const Text(
              'You\'ve achieved the highest level!',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF666666),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
