// FILE: lib/screens/create_test_chapters_screen.dart

import 'package:flutter/material.dart';
import 'create_test_settings_screen.dart';

class CreateTestChaptersScreen extends StatefulWidget {
  final String subject;

  const CreateTestChaptersScreen({
    Key? key,
    required this.subject,
  }) : super(key: key);

  @override
  State<CreateTestChaptersScreen> createState() => _CreateTestChaptersScreenState();
}

class _CreateTestChaptersScreenState extends State<CreateTestChaptersScreen> {
  Set<String> selectedChapters = {};

  // Get chapters based on subject
  List<Map<String, dynamic>> getChapters() {
    switch (widget.subject) {
      case 'Science':
        return [
          {'id': '1', 'title': 'Nutrition in Plants', 'lessons': 5},
          {'id': '2', 'title': 'Nutrition in Animals', 'lessons': 4},
          {'id': '3', 'title': 'Fibre to Fabric', 'lessons': 3},
          {'id': '4', 'title': 'Heat and Temperature', 'lessons': 6},
          {'id': '5', 'title': 'Acids, Bases and Salts', 'lessons': 5},
          {'id': '6', 'title': 'Physical and Chemical Changes', 'lessons': 4},
          {'id': '7', 'title': 'Weather, Climate and Adaptations', 'lessons': 5},
          {'id': '8', 'title': 'Winds, Storms and Cyclones', 'lessons': 4},
          {'id': '9', 'title': 'Soil', 'lessons': 4},
          {'id': '10', 'title': 'Respiration in Organisms', 'lessons': 5},
          {'id': '11', 'title': 'Transportation in Animals and Plants', 'lessons': 6},
          {'id': '12', 'title': 'Reproduction in Plants', 'lessons': 5},
        ];
      case 'Mathematics':
        return [
          {'id': '1', 'title': 'Integers', 'lessons': 5},
          {'id': '2', 'title': 'Fractions and Decimals', 'lessons': 6},
          {'id': '3', 'title': 'Data Handling', 'lessons': 4},
          {'id': '4', 'title': 'Simple Equations', 'lessons': 5},
          {'id': '5', 'title': 'Lines and Angles', 'lessons': 5},
          {'id': '6', 'title': 'The Triangle and its Properties', 'lessons': 4},
          {'id': '7', 'title': 'Congruence of Triangles', 'lessons': 4},
          {'id': '8', 'title': 'Comparing Quantities', 'lessons': 6},
          {'id': '9', 'title': 'Rational Numbers', 'lessons': 5},
          {'id': '10', 'title': 'Practical Geometry', 'lessons': 4},
          {'id': '11', 'title': 'Perimeter and Area', 'lessons': 5},
          {'id': '12', 'title': 'Algebraic Expressions', 'lessons': 5},
        ];
      case 'English':
        return [
          {'id': '1', 'title': 'Three Questions', 'lessons': 4},
          {'id': '2', 'title': 'A Gift of Chappals', 'lessons': 3},
          {'id': '3', 'title': 'Gopal and the Hilsa-fish', 'lessons': 4},
          {'id': '4', 'title': 'The Ashes That Made Trees Bloom', 'lessons': 5},
          {'id': '5', 'title': 'Quality', 'lessons': 4},
          {'id': '6', 'title': 'Expert Detectives', 'lessons': 4},
          {'id': '7', 'title': 'The Invention of Vita-Wonk', 'lessons': 3},
          {'id': '8', 'title': 'Fire: Friend and Foe', 'lessons': 4},
          {'id': '9', 'title': 'A Bicycle in Good Repair', 'lessons': 3},
          {'id': '10', 'title': 'The Story of Cricket', 'lessons': 5},
          {'id': '11', 'title': 'Meadow Surprises', 'lessons': 3},
          {'id': '12', 'title': 'Garden Snake', 'lessons': 2},
        ];
      case 'Social Studies':
        return [
          {'id': '1', 'title': 'Tracing Changes Through a Thousand Years', 'lessons': 5},
          {'id': '2', 'title': 'New Kings and Kingdoms', 'lessons': 4},
          {'id': '3', 'title': 'The Delhi Sultans', 'lessons': 5},
          {'id': '4', 'title': 'The Mughal Empire', 'lessons': 6},
          {'id': '5', 'title': 'Rulers and Buildings', 'lessons': 4},
          {'id': '6', 'title': 'Towns, Traders and Craftspersons', 'lessons': 5},
          {'id': '7', 'title': 'Tribes, Nomads and Settled Communities', 'lessons': 4},
          {'id': '8', 'title': 'Devotional Paths to the Divine', 'lessons': 5},
          {'id': '9', 'title': 'The Making of Regional Cultures', 'lessons': 4},
          {'id': '10', 'title': 'Eighteenth-Century Political Formations', 'lessons': 5},
          {'id': '11', 'title': 'Our Environment', 'lessons': 4},
          {'id': '12', 'title': 'Human Environment - Settlement, Transport', 'lessons': 5},
        ];
      default:
        return [];
    }
  }

  void toggleChapter(String chapterId) {
    setState(() {
      if (selectedChapters.contains(chapterId)) {
        selectedChapters.remove(chapterId);
      } else {
        selectedChapters.add(chapterId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapters = getChapters();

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
              'Select Chapters',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Step 2 of 3: ${widget.subject}',
              style: const TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Selection Info Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F6FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${selectedChapters.length} Chapter${selectedChapters.length != 1 ? 's' : ''} Selected',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Select at least 1 chapter',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
                if (selectedChapters.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        selectedChapters.clear();
                      });
                    },
                    child: const Text(
                      'Clear All',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E68FF),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Chapters List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                final isSelected = selectedChapters.contains(chapter['id']);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => toggleChapter(chapter['id']),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFF2F6FF) : const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF3E68FF) : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Checkbox
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF3E68FF) : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF3E68FF) : const Color(0xFFCCCCCC),
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),

                          const SizedBox(width: 16),

                          // Chapter Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Chapter ${chapter['id']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  chapter['title'],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.normal,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${chapter['lessons']} lessons',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Continue Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF0F0F0), width: 1),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: selectedChapters.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateTestSettingsScreen(
                                subject: widget.subject,
                                chapters: selectedChapters.toList(),
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3E68FF),
                    disabledBackgroundColor: const Color(0xFFE5E7EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue to Settings',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
