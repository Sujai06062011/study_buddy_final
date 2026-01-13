// FILE: lib/screens/my_study_plans_screen.dart

import 'package:flutter/material.dart';
import 'study_planner_selection_screen.dart';
import 'study_plan_view_screen.dart';
import 'study_plan_manager.dart';

class MyStudyPlansScreen extends StatefulWidget {
  const MyStudyPlansScreen({Key? key}) : super(key: key);

  @override
  State<MyStudyPlansScreen> createState() => _MyStudyPlansScreenState();
}

class _MyStudyPlansScreenState extends State<MyStudyPlansScreen> {
  final _planManager = StudyPlanManager();

  String _getChapterName(String subject, int chapterId) {
    final chapterMapping = {
      'Science': {
        1: 'Nutrition in Plants',
        2: 'Nutrition in Animals',
        3: 'Fibre to Fabric',
        4: 'Heat and Temperature',
        5: 'Acids, Bases and Salts',
      },
      'Mathematics': {
        1: 'Integers',
        2: 'Fractions and Decimals',
        3: 'Data Handling',
        4: 'Simple Equations',
        5: 'Lines and Angles',
      },
    };
    return chapterMapping[subject]?[chapterId] ?? 'Chapter $chapterId';
  }

  void _deletePlan(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete Study Plan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F1F1F),
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this study plan? This action cannot be undone.',
            style: TextStyle(
              color: Color(0xFF6B7280),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _planManager.removePlan(index);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Study plan deleted'),
                    backgroundColor: Color(0xFFEF4444),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _viewPlan(SavedStudyPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudyPlanViewScreen(
          subject: plan.subject,
          chapters: plan.chapters,
          timeAvailable: plan.timeAvailable,
          days: plan.days,
          preferredTime: plan.preferredTime,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Created ${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final savedPlans = _planManager.plans;
    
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
          'My Study Plans',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: savedPlans.isEmpty ? _buildEmptyState() : _buildPlansList(savedPlans),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '0 plans created',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 60),
            
            // Calendar Icon
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month,
                size: 60,
                color: Color(0xFF4E7FFF),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'No Study Plans Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Create your first study plan to\norganize your learning schedule',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
            ),

            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StudyPlannerSelectionScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E7FFF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Create Study Plan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlansList(List<SavedStudyPlan> savedPlans) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Text(
            '${savedPlans.length} plan${savedPlans.length != 1 ? '\ncreated' : '\ncreated'}',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              height: 1.3,
            ),
          ),
        ),

        // Plans List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: savedPlans.length,
            itemBuilder: (context, index) {
              final plan = savedPlans[index];
              final firstChapter = plan.chapters.isNotEmpty ? plan.chapters.first : 1;
              final chapterName = _getChapterName(plan.subject, firstChapter);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subject and Delete Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            plan.subject,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _deletePlan(index),
                            child: const Icon(
                              Icons.delete_outline,
                              size: 22,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Chapter Count
                      Text(
                        '${plan.chapterCount} Chapter${plan.chapterCount != 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F1F1F),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Chapter Name
                      Text(
                        chapterName,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Details Row
                      Row(
                        children: [
                          // Days
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${plan.days}\ndays',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              height: 1.3,
                            ),
                          ),

                          const SizedBox(width: 32),

                          // Time
                          const Icon(
                            Icons.access_time,
                            size: 16,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              plan.timeAvailable.replaceAll('/day', '\nhours'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Morning and Created Date
                      Row(
                        children: [
                          const Icon(
                            Icons.wb_sunny_outlined,
                            size: 16,
                            color: Color(0xFFFF9500),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            plan.preferredTime,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatDate(plan.createdAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // View Plan Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _viewPlan(plan),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(
                              color: Color(0xFF4E7FFF),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 18,
                                color: Color(0xFF4E7FFF),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'View Plan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4E7FFF),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: Color(0xFF4E7FFF),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
