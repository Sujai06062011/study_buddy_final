// FILE: lib/screens/study_plan_calendar_screen.dart

import 'package:flutter/material.dart';
import 'study_plan_view_screen.dart';

class StudyPlanCalendarScreen extends StatefulWidget {
  final List<CalendarDay> calendarDays;

  const StudyPlanCalendarScreen({
    Key? key,
    required this.calendarDays,
  }) : super(key: key);

  @override
  State<StudyPlanCalendarScreen> createState() => _StudyPlanCalendarScreenState();
}

class _StudyPlanCalendarScreenState extends State<StudyPlanCalendarScreen> {
  int currentWeekStart = 0;

  final List<String> timeSlots = [
    '07:00', '08:00', '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00', '18:00',
    '19:00', '20:00', '21:00', '22:00'
  ];

  IconData getSessionIcon(String type) {
    switch (type) {
      case 'reading':
        return Icons.menu_book;
      case 'practice':
        return Icons.edit;
      case 'quiz':
        return Icons.check_circle;
      default:
        return Icons.menu_book;
    }
  }

  // Get position and height for a session card
  Map<String, double> getSessionPosition(String startTime, String endTime) {
    final startParts = startTime.split(':');
    final startHour = int.parse(startParts[0]);
    final startMin = int.parse(startParts[1]);
    
    final endParts = endTime.split(':');
    final endHour = int.parse(endParts[0]);
    final endMin = int.parse(endParts[1]);

    final startMinutes = (startHour - 7) * 60 + startMin;
    final endMinutes = (endHour - 7) * 60 + endMin;
    final durationMinutes = endMinutes - startMinutes;

    // Each hour slot is 60px, so 1 minute = 1px
    return {
      'top': startMinutes.toDouble(),
      'height': durationMinutes.toDouble(),
    };
  }

  List<CalendarDay> get visibleDays {
    final endIndex = (currentWeekStart + 7).clamp(0, widget.calendarDays.length);
    return widget.calendarDays.sublist(currentWeekStart, endIndex);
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
          'Study Calendar',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Week Navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF3F4F6)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: currentWeekStart > 0
                      ? () {
                          setState(() {
                            currentWeekStart = (currentWeekStart - 7).clamp(0, widget.calendarDays.length - 1);
                          });
                        }
                      : null,
                  icon: Icon(
                    Icons.chevron_left,
                    color: currentWeekStart > 0 ? const Color(0xFF4E7FFF) : const Color(0xFFD1D5DB),
                  ),
                ),
                Text(
                  visibleDays.isNotEmpty
                      ? '${_formatDate(visibleDays.first.date)} - ${_formatDate(visibleDays.last.date)}'
                      : '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                IconButton(
                  onPressed: currentWeekStart + 7 < widget.calendarDays.length
                      ? () {
                          setState(() {
                            currentWeekStart = (currentWeekStart + 7).clamp(0, widget.calendarDays.length - 7);
                          });
                        }
                      : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: currentWeekStart + 7 < widget.calendarDays.length
                        ? const Color(0xFF4E7FFF)
                        : const Color(0xFFD1D5DB),
                  ),
                ),
              ],
            ),
          ),

          // Calendar Grid
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Days Header
                  Container(
                    color: const Color(0xFFFAFAFA),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        const SizedBox(width: 50), // Time column width
                        ...visibleDays.map((day) {
                          return Expanded(
                            child: Column(
                              children: [
                                Text(
                                  day.dayName.substring(0, 3),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF999999),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: day.sessions.isNotEmpty
                                        ? const Color(0xFF4E7FFF)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${day.dayNumber}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: day.sessions.isNotEmpty
                                          ? Colors.white
                                          : const Color(0xFF1F1F1F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),

                  // Time Grid with Sessions
                  SizedBox(
                    height: timeSlots.length * 60.0,
                    child: Stack(
                      children: [
                        // Grid Background
                        Column(
                          children: timeSlots.map((time) {
                            return Row(
                              children: [
                                // Time Label
                                SizedBox(
                                  width: 50,
                                  height: 60,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8, top: 4),
                                    child: Text(
                                      time,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF999999),
                                      ),
                                    ),
                                  ),
                                ),
                                // Day Cells
                                ...List.generate(visibleDays.length, (index) {
                                  return Expanded(
                                    child: Container(
                                      height: 60,
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          top: BorderSide(color: Color(0xFFF0F0F0)),
                                          left: BorderSide(color: Color(0xFFF5F5F5)),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          }).toList(),
                        ),

                        // Session Cards
                        ...visibleDays.asMap().entries.map((entry) {
                          final dayIndex = entry.key;
                          final day = entry.value;
                          final columnWidth = (MediaQuery.of(context).size.width - 50) / visibleDays.length;

                          return Positioned(
                            left: 50 + (dayIndex * columnWidth),
                            top: 0,
                            width: columnWidth - 2,
                            height: timeSlots.length * 60.0,
                            child: Stack(
                              children: day.sessions.map((session) {
                                final position = getSessionPosition(session.startTime, session.endTime);
                                return Positioned(
                                  top: position['top']!,
                                  left: 2,
                                  right: 2,
                                  height: position['height']!,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: session.bgColor,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border(
                                        left: BorderSide(
                                          color: session.color,
                                          width: 3,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 2,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              getSessionIcon(session.type),
                                              size: 12,
                                              color: session.color,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                session.chapterTitle,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF1F1F1F),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          session.startTime,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }
}
