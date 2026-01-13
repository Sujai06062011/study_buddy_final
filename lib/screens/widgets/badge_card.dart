// FILE: lib/screens/widgets/badge_card.dart

import 'package:flutter/material.dart' hide Badge;
import '../../models/badge_model.dart';

enum BadgeCardSize { small, medium, large }

class BadgeCard extends StatelessWidget {
  final Badge badge;
  final UserBadge userBadge;
  final BadgeCardSize size;
  final VoidCallback? onTap;

  const BadgeCard({
    Key? key,
    required this.badge,
    required this.userBadge,
    this.size = BadgeCardSize.medium,
    this.onTap,
  }) : super(key: key);

  double get _progress => userBadge.target > 0
      ? (userBadge.progress / userBadge.target * 100).clamp(0, 100)
      : 0;

  String get _earnedDate {
    if (userBadge.earnedAt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(userBadge.earnedAt!);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${userBadge.earnedAt!.day}/${userBadge.earnedAt!.month}/${userBadge.earnedAt!.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isEarned = userBadge.earned;
    final badgeColor = Color(int.parse(badge.color.replaceFirst('#', '0xFF')));

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: _getPadding(),
        decoration: BoxDecoration(
          color: isEarned ? Colors.white : const Color(0xFFF5F5F5),
          border: Border.all(
            color: isEarned ? badgeColor : const Color(0xFFE0E0E0),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Category ribbon
            if (isEarned && size != BadgeCardSize.small)
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                  child: Text(
                    badge.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Badge icon
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  badge.icon,
                  style: TextStyle(
                    fontSize: _getIconSize(),
                    color: isEarned ? null : Colors.grey,
                  ),
                ),
                if (!isEarned)
                  Icon(
                    Icons.lock,
                    size: _getIconSize() * 0.5,
                    color: const Color(0xFF999999),
                  ),
              ],
            ),

            if (isEarned)
              Icon(
                Icons.check_circle,
                color: badgeColor,
                size: 14,
              ),

            const SizedBox(height: 6),

            // Badge name
            Flexible(
              child: Text(
                badge.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: size == BadgeCardSize.small ? 11 : 13,
                  fontWeight: FontWeight.w600,
                  color: isEarned ? const Color(0xFF222222) : const Color(0xFF999999),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Badge description
            if (size != BadgeCardSize.small) ...[
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  badge.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: isEarned ? const Color(0xFF666666) : const Color(0xFFAAAAAA),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],

            const SizedBox(height: 6),

            // Earned or Progress
            if (isEarned)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8FCF1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '✓ Earned',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00C2A8),
                      ),
                    ),
                  ),
                  if (size != BadgeCardSize.small && _earnedDate.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      _earnedDate,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF999999),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (size != BadgeCardSize.small) ...[
                    const SizedBox(height: 3),
                    Text(
                      '+${badge.points} pts',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ],
              )
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progress / 100,
                      backgroundColor: const Color(0xFFE0E0E0),
                      valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${userBadge.progress}/${userBadge.target}',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF999999),
                        ),
                      ),
                      Text(
                        '${_progress.toInt()}%',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                  if (size != BadgeCardSize.small) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Earn ${badge.points} points',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF999999),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case BadgeCardSize.small:
        return const EdgeInsets.all(6);
      case BadgeCardSize.medium:
        return const EdgeInsets.all(10);
      case BadgeCardSize.large:
        return const EdgeInsets.all(14);
    }
  }

  double _getIconSize() {
    switch (size) {
      case BadgeCardSize.small:
        return 28;
      case BadgeCardSize.medium:
        return 36;
      case BadgeCardSize.large:
        return 44;
    }
  }
}
