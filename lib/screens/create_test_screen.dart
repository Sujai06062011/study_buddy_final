// FILE: lib/screens/create_test_screen.dart

import 'package:flutter/material.dart';
import 'create_test_chapters_screen.dart';

class CreateTestScreen extends StatelessWidget {
  const CreateTestScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {
        'name': 'Science',
        'icon': '🔬',
        'color': const Color(0xFF2D9F6B),
        'bgColor': const Color(0xFFE8FCF1),
      },
      {
        'name': 'Mathematics',
        'icon': '📐',
        'color': const Color(0xFF5B7FDB),
        'bgColor': const Color(0xFFEEF2FF),
      },
      {
        'name': 'English',
        'icon': '📚',
        'color': const Color(0xFFE8A855),
        'bgColor': const Color(0xFFFFF4E1),
      },
      {
        'name': 'Social Studies',
        'icon': '🌍',
        'color': const Color(0xFFE17B9C),
        'bgColor': const Color(0xFFFFE8EF),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create Your Own Test',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Step 1 of 3: Select Subject',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F6FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E68FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.edit_note,
                      color: Color(0xFF3E68FF),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Your Own Test',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF222222),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Select a subject, choose chapters, customize question types, and schedule your test. Perfect for exam preparation!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Subject Selection Title
            const Text(
              'Select Subject',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222222),
              ),
            ),

            const SizedBox(height: 16),

            // Subject Cards
            ...subjects.map((subject) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateTestChaptersScreen(
                          subject: subject['name'] as String,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: subject['bgColor'] as Color,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: (subject['color'] as Color).withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Icon Circle
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              subject['icon'] as String,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Subject Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject['name'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF222222),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Grade 7 • CBSE',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Arrow Icon
                        Icon(
                          Icons.chevron_right,
                          color: subject['color'] as Color,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
