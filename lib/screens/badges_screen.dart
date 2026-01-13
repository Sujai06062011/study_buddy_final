// FILE: lib/screens/badges_screen.dart

import 'package:flutter/material.dart' hide Badge;
import '../models/badge_model.dart';
import '../data/badges_data.dart';
import '../services/achievement_service.dart';
import 'widgets/badge_card.dart';
import 'widgets/badge_progress_widget.dart';
import 'widgets/badge_unlock_modal.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({Key? key}) : super(key: key);

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  final AchievementService _achievementService = AchievementService();
  late Future<Achievement> _achievementsFuture;
  String _filterType = 'all'; // 'all', 'earned', 'locked'
  String _category = 'all'; // 'all', 'milestone', 'achievement', 'mastery'

  @override
  void initState() {
    super.initState();
    _achievementsFuture = _achievementService.getAchievements();
  }

  void _refreshAchievements() {
    setState(() {
      _achievementsFuture = _achievementService.getAchievements();
    });
  }

  List<Map<String, dynamic>> _getFilteredBadges(Achievement achievement) {
    List<Badge> badges = _category == 'all' 
        ? ALL_BADGES 
        : getBadgesByCategory(_category);

    return badges.map((badge) {
      final userBadge = achievement.badges.firstWhere(
        (ub) => ub.badgeId == badge.id,
      );
      return {'badge': badge, 'userBadge': userBadge};
    }).where((item) {
      final userBadge = item['userBadge'] as UserBadge;
      if (_filterType == 'earned') return userBadge.earned;
      if (_filterType == 'locked') return !userBadge.earned;
      return true;
    }).toList();
  }

  int _getCategoryBadgeCount(String cat) {
    if (cat == 'all') return ALL_BADGES.length;
    return getBadgesByCategory(cat).length;
  }

  int _getCategoryEarnedCount(String cat, Achievement achievement) {
    final badges = cat == 'all' ? ALL_BADGES : getBadgesByCategory(cat);
    return badges.where((b) {
      final userBadge = achievement.badges.firstWhere((ub) => ub.badgeId == b.id);
      return userBadge.earned;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Achievements',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFF666666)),
            onPressed: () {
              // Show info dialog
            },
          ),
        ],
      ),
      body: FutureBuilder<Achievement>(
        future: _achievementsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final achievement = snapshot.data!;
          final filteredBadges = _getFilteredBadges(achievement);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level Progress Card
                BadgeProgressWidget(
                  points: achievement.totalPoints,
                  level: achievement.level,
                ),
                const SizedBox(height: 16),

                // Stats Overview
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        '🏆',
                        'Earned',
                        '${achievement.totalBadges}/${ALL_BADGES.length}',
                        const Color(0xFFFFF7E6),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        '⭐',
                        'Points',
                        '${achievement.totalPoints}',
                        const Color(0xFFE8FCF1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        '📊',
                        'Level',
                        '${achievement.level}',
                        const Color(0xFFF2F6FF),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Filter Tabs
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterButton('All', 'all'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFilterButton('Earned', 'earned'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFilterButton('Locked', 'locked'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category Dropdown
                const Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF666666),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF666666)),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF222222),
                        fontWeight: FontWeight.w500,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(
                            'All Badges (${_getCategoryEarnedCount('all', achievement)}/${_getCategoryBadgeCount('all')})',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'milestone',
                          child: Text(
                            '🎯 Milestone (${_getCategoryEarnedCount('milestone', achievement)}/${_getCategoryBadgeCount('milestone')})',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'achievement',
                          child: Text(
                            '🏆 Achievement (${_getCategoryEarnedCount('achievement', achievement)}/${_getCategoryBadgeCount('achievement')})',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'mastery',
                          child: Text(
                            '💎 Mastery (${_getCategoryEarnedCount('mastery', achievement)}/${_getCategoryBadgeCount('mastery')})',
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _category = value!;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Badges Grid Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Badges',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF222222),
                      ),
                    ),
                    Text(
                      '${filteredBadges.length} badge${filteredBadges.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Badges Grid
                filteredBadges.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          children: [
                            Text('🔍', style: TextStyle(fontSize: 40)),
                            SizedBox(height: 8),
                            Text(
                              'No badges found',
                              style: TextStyle(color: Color(0xFF999999)),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Try changing your filters',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFAAAAAA),
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: filteredBadges.length,
                        itemBuilder: (context, index) {
                          final item = filteredBadges[index];
                          return BadgeCard(
                            badge: item['badge'] as Badge,
                            userBadge: item['userBadge'] as UserBadge,
                            size: BadgeCardSize.medium,
                            onTap: () {
                              _showBadgeDetail(
                                item['badge'] as Badge,
                                item['userBadge'] as UserBadge,
                              );
                            },
                          );
                        },
                      ),

                // Category Progress Summary
                if (_category == 'all') ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Progress by Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCategoryProgress('milestone', '🎯 Milestone', achievement),
                  const SizedBox(height: 8),
                  _buildCategoryProgress('achievement', '🏆 Achievement', achievement),
                  const SizedBox(height: 8),
                  _buildCategoryProgress('mastery', '💎 Mastery', achievement),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String emoji, String label, String value, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF666666),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, String value) {
    final isActive = _filterType == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = value;
        });
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF3E68FF) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : const Color(0xFF666666),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryProgress(String category, String label, Achievement achievement) {
    final total = _getCategoryBadgeCount(category);
    final earned = _getCategoryEarnedCount(category, achievement);
    final percent = (earned / total) * 100;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222222),
                ),
              ),
              Text(
                '$earned/$total',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF666666),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3E68FF)),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  void _showBadgeDetail(Badge badge, UserBadge userBadge) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                badge.icon,
                style: const TextStyle(fontSize: 60),
              ),
              const SizedBox(height: 16),
              Text(
                badge.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(int.parse(badge.color.replaceFirst('#', '0xFF'))),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(int.parse(badge.color.replaceFirst('#', '0xFF'))).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge.category.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(int.parse(badge.color.replaceFirst('#', '0xFF'))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${badge.points} Points',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E68FF),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF2F6FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      color: Color(0xFF3E68FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
