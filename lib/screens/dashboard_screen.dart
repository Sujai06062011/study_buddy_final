// FILE: lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import '../services/achievement_service.dart';
import '../services/auth_service.dart';
import '../services/curriculum_service.dart';
import '../models/badge_model.dart';
import 'settings_screen.dart';
import 'achievements_screen.dart';
import 'progress_screen.dart';
import 'grade_screen.dart';
import 'study_planner_screen.dart';
import 'my_study_plans_screen.dart';
import 'create_test_screen.dart';
import 'my_tests_screen.dart';
import 'parent_dashboard_screen.dart';
import 'badges_screen.dart';
import 'career_exploration_screen.dart';
import 'my_goals_screen.dart';
import '../widgets/home_ai_chat_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int? _userGrade;
  String _userName = 'User';
  String _gradeEmoji = '🌱';
  String _gradeName = 'Grade';
  String _gradeDescription = 'CBSE (NCERT Syllabus)';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final grade = AuthService.getCurrentUserGrade();
    final name = AuthService.getCurrentUserName();
    
    if (grade != null) {
      final gradeInfo = await CurriculumService.getGradeInfo(grade);
      setState(() {
        _userGrade = grade;
        _userName = name;
        _gradeEmoji = gradeInfo['emoji'] ?? '🌱';
        _gradeName = gradeInfo['name'] ?? 'Grade $grade';
        _gradeDescription = gradeInfo['description'] ?? 'CBSE (NCERT Syllabus)';
      });
    } else {
      setState(() {
        _userName = name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hi, $_userName 👋',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    },
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF4E7FFF),
                      child: Text(
                        _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Achievements Card
              FutureBuilder<Achievement>(
                future: AchievementService().getAchievements(),
                builder: (context, snapshot) {
                  int level = 1;
                  int points = 0;
                  int badges = 0;

                  if (snapshot.hasData) {
                    level = snapshot.data!.level;
                    points = snapshot.data!.totalPoints;
                    badges = snapshot.data!.totalBadges;
                  }

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BadgesScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Achievements',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Level $level • $points pts',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: points > 0 
                                        ? const Color(0xFF10B981) 
                                        : const Color(0xFF6B7280),
                                    fontWeight: points > 0 
                                        ? FontWeight.w600 
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Student Progress Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProgressScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Text('📊', style: TextStyle(fontSize: 24)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Student Progress',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Color(0xFF4E7FFF),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Continue where you left off
              const Text(
                'Continue where you left off',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chapter 4 - Heat and Temperature',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 8,
                        backgroundColor: Color(0xFFE5E7EB),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF4E7FFF),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '60% Complete - Keep going!',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Select Your Grade (Dynamic based on user)
              if (_userGrade != null) ...[
                const Text(
                  'Select Your Grade',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GradeScreen(gradeNumber: _userGrade!),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(_gradeEmoji, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _gradeName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _gradeDescription,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Color(0xFF10B981),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Quick Actions
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _buildQuickAction(
                context,
                '📅',
                'Study Planner',
                const Color(0xFFEFF6FF),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '📖',
                'My Study Plans',
                const Color(0xFFF0F9FF),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyStudyPlansScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '📝',
                'Create Your Own Test',
                const Color(0xFFFFFBEB),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CreateTestScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '📋',
                'My Tests',
                const Color(0xFFECFDF5),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MyTestsScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '👨‍👩‍👧',
                'Parent Dashboard',
                const Color(0xFFFCE7F3),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ParentDashboardScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '💼',
                'Career Exploration',
                const Color(0xFFE8F0FF),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CareerExplorationScreen()),
                ),
              ),
              const SizedBox(height: 8),
              _buildQuickAction(
                context,
                '🎯',
                'My Goals',
                const Color(0xFFE8FCF1),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyGoalsScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, controller) => const HomeAIChatWidget(),
            ),
          );
        },
        label: const Text(
          'Ask Li',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        icon: const Icon(Icons.chat_bubble, size: 22),
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: Colors.white,
        elevation: 6,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildQuickAction(
    BuildContext context,
    String emoji,
    String title,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF6B7280),
            ),
          ],
        ),
      ),
    );
  }
}