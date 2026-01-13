// FILE: lib/screens/study_plan_view_screen.dart

import 'package:flutter/material.dart';
import 'study_plan_calendar_screen.dart';
import 'study_plan_manager.dart';
import 'dashboard_screen.dart';

class StudyPlanViewScreen extends StatefulWidget {
  final String subject;
  final List<int> chapters;
  final String timeAvailable;
  final int days;
  final String preferredTime;

  const StudyPlanViewScreen({
    Key? key,
    required this.subject,
    required this.chapters,
    required this.timeAvailable,
    required this.days,
    required this.preferredTime,
  }) : super(key: key);

  @override
  State<StudyPlanViewScreen> createState() => _StudyPlanViewScreenState();
}

class _StudyPlanViewScreenState extends State<StudyPlanViewScreen> {
  bool isSaved = false;

  // Chapter mapping for titles
  String getChapterTitle(int chapterId) {
    final chapterMapping = {
      'Science': {
        1: 'Nutrition in Plants',
        2: 'Nutrition in Animals',
        3: 'Fibre to Fabric',
        4: 'Heat and Temperature',
        5: 'Acids, Bases and Salts',
        6: 'Physical and Chemical Changes',
        7: 'Weather, Climate and Adaptations',
        8: 'Winds, Storms and Cyclones',
        9: 'Soil',
        10: 'Respiration in Organisms',
        11: 'Transportation in Animals and Plants',
        12: 'Reproduction in Plants',
      },
      'Mathematics': {
        1: 'Integers',
        2: 'Fractions and Decimals',
        3: 'Data Handling',
        4: 'Simple Equations',
        5: 'Lines and Angles',
        6: 'The Triangle and its Properties',
        7: 'Congruence of Triangles',
        8: 'Comparing Quantities',
        9: 'Rational Numbers',
        10: 'Practical Geometry',
        11: 'Perimeter and Area',
        12: 'Algebraic Expressions',
      },
      'English': {
        1: 'Three Questions',
        2: 'A Gift of Chappals',
        3: 'Gopal and the Hilsa Fish',
        4: 'The Ashes That Made Trees Bloom',
        5: 'Quality',
        6: 'Expert Detectives',
        7: 'The Invention of Vita-Wonk',
        8: 'Fire Friend and Foe',
        9: 'A Bicycle in Good Repair',
        10: 'The Story of Cricket',
        11: 'Golu Grows a Nose',
        12: 'The Tiny Teacher',
      },
      'Social Studies': {
        1: 'On Equality',
        2: 'Role of the Government in Health',
        3: 'How the State Government Works',
        4: 'Growing up as Boys and Girls',
        5: 'Women Change the World',
        6: 'Understanding Media',
        7: 'Understanding Advertising',
        8: 'Markets Around Us',
        9: 'A Shirt in the Market',
        10: 'Struggles for Equality',
        11: 'Environment',
        12: 'Tracing Changes Through a Thousand Years',
      },
    };

    return chapterMapping[widget.subject]?[chapterId] ?? 'Chapter $chapterId';
  }

  // Generate calendar data
  List<CalendarDay> generateCalendarData() {
    final colors = [
      {'bg': const Color(0xFFE8F4FF), 'color': const Color(0xFF3E68FF)},
      {'bg': const Color(0xFFFFF4E8), 'color': const Color(0xFFFF9500)},
      {'bg': const Color(0xFFE8FFE8), 'color': const Color(0xFF00C853)},
      {'bg': const Color(0xFFFFE8F4), 'color': const Color(0xFFE91E63)},
    ];

    final calendarDays = <CalendarDay>[];
    final today = DateTime.now();

    // Get start time based on preferred time
    String getPreferredStartTime() {
      switch (widget.preferredTime) {
        case 'Morning':
          return '07:00';
        case 'Afternoon':
          return '14:00';
        case 'Evening':
          return '18:00';
        case 'Night':
          return '20:00';
        default:
          return '07:00';
      }
    }

    // Parse daily time to minutes
    int getDailyMinutes() {
      if (widget.timeAvailable.contains('1-1.5')) return 75;
      if (widget.timeAvailable.contains('1.5-2')) return 105;
      if (widget.timeAvailable.contains('2-3')) return 150;
      return 90;
    }

    final startTime = getPreferredStartTime();
    final dailyMinutes = getDailyMinutes();
    const sessionsPerChapter = 3; // reading, practice, quiz
    final totalSessions = widget.chapters.length * sessionsPerChapter;
    final sessionsPerDay = (totalSessions / widget.days).ceil();

    int sessionIndex = 0;

    for (int dayIndex = 0; dayIndex < widget.days; dayIndex++) {
      final date = DateTime(today.year, today.month, today.day + dayIndex);
      final daySessions = <CalendarSession>[];
      final sessionDuration = dailyMinutes ~/ sessionsPerDay;

      var currentTime = startTime;

      for (int i = 0; i < sessionsPerDay && sessionIndex < totalSessions; i++) {
        final chapterIndex = sessionIndex ~/ sessionsPerChapter;
        final sessionType = sessionIndex % sessionsPerChapter;

        if (chapterIndex < widget.chapters.length) {
          final chapterId = widget.chapters[chapterIndex];
          final color = colors[chapterIndex % colors.length];

          // Calculate end time
          final parts = currentTime.split(':');
          final hours = int.parse(parts[0]);
          final minutes = int.parse(parts[1]);
          final totalMinutes = hours * 60 + minutes + sessionDuration;
          final endHours = totalMinutes ~/ 60;
          final endMinutes = totalMinutes % 60;
          final endTime = '${endHours.toString().padLeft(2, '0')}:${endMinutes.toString().padLeft(2, '0')}';

          String type;
          String sessionTitle;

          if (sessionType == 0) {
            type = 'reading';
            sessionTitle = getChapterTitle(chapterId);
          } else if (sessionType == 1) {
            type = 'practice';
            sessionTitle = 'Practice: ${getChapterTitle(chapterId)}';
          } else {
            type = 'quiz';
            sessionTitle = 'Quiz: ${getChapterTitle(chapterId)}';
          }

          daySessions.add(CalendarSession(
            id: 'session-$dayIndex-$i',
            chapterTitle: sessionTitle,
            startTime: currentTime,
            endTime: endTime,
            type: type,
            color: color['color']!,
            bgColor: color['bg']!,
          ));

          currentTime = endTime;
          sessionIndex++;
        }
      }

      calendarDays.add(CalendarDay(
        date: date,
        dayName: _getDayName(date.weekday),
        dayNumber: date.day,
        sessions: daySessions,
      ));
    }

    return calendarDays;
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  void _savePlan() {
    // Create study plan object
    final plan = SavedStudyPlan(
      subject: widget.subject,
      chapters: widget.chapters,
      timeAvailable: widget.timeAvailable,
      days: widget.days,
      preferredTime: widget.preferredTime,
    );
    
    // Save to manager
    StudyPlanManager().addPlan(plan);
    
    // Show save success state
    setState(() {
      isSaved = true;
    });
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Study plan saved successfully!'),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 2),
      ),
    );
    
    // Reset saved state after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          isSaved = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final calendarData = generateCalendarData();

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
          'Your Study Plan',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Subject info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF3F4F6)),
              ),
            ),
            child: Text(
              '${widget.subject} • ${widget.chapters.length} chapter${widget.chapters.length != 1 ? 's' : ''}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plan Overview
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F6FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: Color(0xFF4E7FFF),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Plan Overview',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.timeAvailable,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Text(
                              '•',
                              style: TextStyle(color: Color(0xFF6B7280)),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${widget.days} day${widget.days != 1 ? 's' : ''}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Day-by-Day Schedule Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '📅 Day-by-Day Schedule',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F1F1F),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudyPlanCalendarScreen(
                                calendarDays: calendarData,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F6FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month,
                                size: 14,
                                color: Color(0xFF4E7FFF),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Calendar',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4E7FFF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Day Cards
                  ...calendarData.asMap().entries.map((entry) {
                    final dayData = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          // Day Header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE8FCEF),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dayData.dayName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F1F1F),
                                  ),
                                ),
                                Text(
                                  '${dayData.sessions.length} session${dayData.sessions.length != 1 ? 's' : ''}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Sessions
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Column(
                              children: dayData.sessions.map((session) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: session.bgColor,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border(
                                        left: BorderSide(
                                          color: session.color,
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                session.chapterTitle,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF1F1F1F),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${session.startTime} - ${session.endTime}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF6B7280),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  // Study Tips
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9F0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFB800),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              '💡',
                              style: TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Study Tips',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '• Take 5-minute breaks between sessions',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '• Make notes while studying',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '• Complete practice questions honestly',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '• Revise difficult topics on the final day',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Footer Buttons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF3F4F6)),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _savePlan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSaved
                          ? const Color(0xFFE8FCEF)
                          : const Color(0xFFFFF4E8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSaved
                              ? const Color(0xFF00C2A8)
                              : const Color(0xFFFF9500),
                          width: 2,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isSaved)
                          const Icon(
                            Icons.check_circle,
                            size: 18,
                            color: Color(0xFF00C2A8),
                          ),
                        if (isSaved) const SizedBox(width: 8),
                        Text(
                          isSaved ? 'Plan Saved!' : 'Save Plan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isSaved
                                ? const Color(0xFF00C2A8)
                                : const Color(0xFFFF9500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to dashboard/home screen
                      // Pop all screens and go back to home
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => DashboardScreen()),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E7FFF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 20, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Start Studying',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Data classes
class CalendarSession {
  final String id;
  final String chapterTitle;
  final String startTime;
  final String endTime;
  final String type;
  final Color color;
  final Color bgColor;

  CalendarSession({
    required this.id,
    required this.chapterTitle,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.color,
    required this.bgColor,
  });
}

class CalendarDay {
  final DateTime date;
  final String dayName;
  final int dayNumber;
  final List<CalendarSession> sessions;

  CalendarDay({
    required this.date,
    required this.dayName,
    required this.dayNumber,
    required this.sessions,
  });
}
