import 'package:flutter/material.dart';

/// Helper function to darken a color
Color _darkenColor(Color color, [double amount = 0.1]) {
  final hsl = HSLColor.fromColor(color);
  final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  return hslDark.toColor();
}

/// Helper function to lighten a color
Color _lightenColor(Color color, [double amount = 0.1]) {
  final hsl = HSLColor.fromColor(color);
  final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
  return hslLight.toColor();
}

/// Main widget for displaying chapter content with beautiful formatting
class ChapterContentDisplay extends StatelessWidget {
  final String contentType; // 'simple_overview', 'read_mode', 'must_know', etc.
  final String content;
  final String chapterTitle;

  const ChapterContentDisplay({
    Key? key,
    required this.contentType,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (contentType) {
      case 'simple_overview':
        return SimpleOverviewWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      case 'read_mode':
        return ReadModeWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      case 'must_know':
        return MustKnowWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      case 'good_to_know':
        return GoodToKnowWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      case 'pre_requisite':
        return PreRequisiteWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      case 'industry_insights':
        return IndustryInsightsWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
      default:
        return DefaultContentWidget(
          content: content,
          chapterTitle: chapterTitle,
        );
    }
  }
}

/// Simple Overview Widget - Clean and easy to read
class SimpleOverviewWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const SimpleOverviewWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sections = _parseContent(content);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE3F2FD),
            const Color(0xFFF3E8FF),
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(
                icon: Icons.lightbulb_outline,
                title: 'Simple Overview',
                subtitle: 'Quick understanding of the chapter',
                color: Colors.blue,
              ),
              const SizedBox(height: 24),

              // Chapter Title
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  chapterTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Content Sections
              ...sections.map((section) => _buildSection(section)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(ContentSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (section.title.isNotEmpty) ...[
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBBDEFB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.bookmark,
                        color: const Color(0xFF1976D2),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        section.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              ...section.points.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF42A5F5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Color(0xFF4A5568),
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
      ),
    );
  }

  Widget _buildHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<ContentSection> _parseContent(String content) {
    // Simple parser - you can enhance this based on your content structure
    final lines = content.split('\n');
    final sections = <ContentSection>[];
    ContentSection? currentSection;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // Check if it's a heading (starts with ** or ##)
      if (line.startsWith('**') || line.startsWith('##')) {
        if (currentSection != null) {
          sections.add(currentSection);
        }
        currentSection = ContentSection(
          title: line.replaceAll('**', '').replaceAll('##', '').trim(),
          points: [],
        );
      } else if (line.startsWith('-') || line.startsWith('•')) {
        // Bullet point
        final point = line.substring(1).trim();
        if (currentSection != null) {
          currentSection.points.add(point);
        } else {
          currentSection = ContentSection(title: '', points: [point]);
        }
      } else {
        // Regular text
        if (currentSection != null) {
          currentSection.points.add(line);
        } else {
          currentSection = ContentSection(title: '', points: [line]);
        }
      }
    }

    if (currentSection != null) {
      sections.add(currentSection);
    }

    return sections;
  }
}

/// Read Mode Widget - Detailed explanations with examples
class ReadModeWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const ReadModeWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sections = _parseReadModeContent(content);

    return Container(
      color: const Color(0xFFFAFAFA),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with chapter title
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF7E57C2),
                      const Color(0xFF5E35B1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.menu_book,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      chapterTitle,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Content sections
              ...sections.map((section) => _buildReadSection(section)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadSection(ReadModeSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          if (section.title.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(
                    color: const Color(0xFF7E57C2),
                    width: 4,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                section.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Key Idea (Yellow card)
          if (section.keyIdea.isNotEmpty)
            _buildInfoCard(
              icon: Icons.tips_and_updates,
              title: 'Key Idea',
              content: section.keyIdea,
              color: const Color(0xFFF59E0B), // Amber
            ),

          // Definition (Blue card)
          if (section.definition.isNotEmpty)
            _buildInfoCard(
              icon: Icons.description,
              title: 'Definition',
              content: section.definition,
              color: const Color(0xFF3B82F6), // Blue
            ),

          // Explanation (Gray card)
          if (section.explanation.isNotEmpty)
            _buildInfoCard(
              icon: Icons.article,
              title: 'Explanation',
              content: section.explanation,
              color: const Color(0xFF6B7280), // Gray
            ),

          // Example (Green card)
          if (section.example.isNotEmpty)
            _buildInfoCard(
              icon: Icons.lightbulb,
              title: section.example.toLowerCase().contains('question') ? 'Example Question' : 'Example',
              content: section.example,
              color: const Color(0xFF10B981), // Green
            ),

          // Real-Life Connection (Purple card)
          if (section.realLife.isNotEmpty)
            _buildInfoCard(
              icon: Icons.public,
              title: 'Real-Life Connection',
              content: section.realLife,
              color: const Color(0xFF8B5CF6), // Purple
            ),

          // Try Yourself (Orange card)
          if (section.tryYourself.isNotEmpty)
            _buildInfoCard(
              icon: Icons.edit_note,
              title: 'Try Yourself',
              content: section.tryYourself,
              color: const Color(0xFFF97316), // Orange
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _darkenColor(color, 0.2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Color(0xFF4A5568),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ReadModeSection> _parseReadModeContent(String content) {
    final sections = <ReadModeSection>[];
    final lines = content.split('\n');
    
    ReadModeSection? currentSection;
    String? currentField;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // Check for numbered section titles (1., 2., 3., etc.)
      final numberMatch = RegExp(r'^(\d+)\.\s+(.+)$').firstMatch(line);
      if (numberMatch != null) {
        if (currentSection != null) {
          sections.add(currentSection);
        }
        currentSection = ReadModeSection(
          title: '${numberMatch.group(1)}. ${numberMatch.group(2)}',
        );
        currentField = null;
        continue;
      }

      // Check for field labels with colon
      if (line.endsWith(':')) {
        final fieldLower = line.toLowerCase();
        if (fieldLower.contains('key idea')) {
          currentField = 'keyIdea';
        } else if (fieldLower.contains('definition')) {
          currentField = 'definition';
        } else if (fieldLower.contains('explanation') || fieldLower.contains('step-by-step')) {
          currentField = 'explanation';
        } else if (fieldLower.contains('example')) {
          currentField = 'example';
        } else if (fieldLower.contains('real-life')) {
          currentField = 'realLife';
        } else if (fieldLower.contains('try yourself')) {
          currentField = 'tryYourself';
        }
        continue;
      }

      // Add content to current field
      if (currentSection == null) {
        currentSection = ReadModeSection(title: '');
      }
      
      if (currentField == 'keyIdea') {
        currentSection.keyIdea += line + '\n';
      } else if (currentField == 'definition') {
        currentSection.definition += line + '\n';
      } else if (currentField == 'explanation') {
        currentSection.explanation += line + '\n';
      } else if (currentField == 'example') {
        currentSection.example += line + '\n';
      } else if (currentField == 'realLife') {
        currentSection.realLife += line + '\n';
      } else if (currentField == 'tryYourself') {
        currentSection.tryYourself += line + '\n';
      }
    }

    if (currentSection != null) {
      sections.add(currentSection);
    }

    return sections;
  }
}

/// Must Know Widget - Exam-focused important points
class MustKnowWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const MustKnowWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final points = _parseMustKnowContent(content);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFEBEE),
            const Color(0xFFFFF3E0),
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFFE53935), const Color(0xFFFB8C00)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Must-Know Concepts',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            chapterTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Important note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECB3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCA28), width: 2),
                ),
                child: Row(
                  children: [
                    Icon(Icons.priority_high, color: const Color(0xFFFF6F00)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Important NCERT Exam-Relevant Points',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Points
              ...points.asMap().entries.map((entry) {
                return _buildMustKnowPoint(entry.key + 1, entry.value);
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMustKnowPoint(int number, MustKnowPoint point) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with number
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [const Color(0xFFE53935), const Color(0xFFFB8C00)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$number',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      point.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFB71C1C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    point.content,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  if (point.subPoints.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...point.subPoints.map((subPoint) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFB8C00),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                subPoint,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: Color(0xFF4A5568),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<MustKnowPoint> _parseMustKnowContent(String content) {
    final points = <MustKnowPoint>[];
    final lines = content.split('\n');
    
    MustKnowPoint? currentPoint;
    
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // Check if it's a numbered point
      final numberMatch = RegExp(r'^(\d+)\.\s*\*\*(.+?)\*\*:?\s*(.*)').firstMatch(line);
      if (numberMatch != null) {
        if (currentPoint != null) {
          points.add(currentPoint);
        }
        currentPoint = MustKnowPoint(
          title: numberMatch.group(2)!,
          content: numberMatch.group(3)!,
          subPoints: [],
        );
      } else if (line.startsWith('-')) {
        // Sub-point
        if (currentPoint != null) {
          currentPoint.subPoints.add(line.substring(1).trim());
        }
      } else if (currentPoint != null) {
        // Continue content
        currentPoint.content += ' ' + line;
      }
    }

    if (currentPoint != null) {
      points.add(currentPoint);
    }

    return points;
  }
}

/// Pre-Requisite Widget - Review basics before diving in
class PreRequisiteWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const PreRequisiteWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final prerequisites = _parsePrerequisites(content);

    return Container(
      color: const Color(0xFFFFF8E1),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFD54F), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFECB3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.school,
                        color: const Color(0xFFFF6F00),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pre-Requisites',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFFF6F00),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Review basics before diving in',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Prerequisites
              ...prerequisites.map((prereq) => _buildPrerequisiteCard(prereq)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrerequisiteCard(PrerequisiteConcept prereq) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFECB3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: const Color(0xFFFFA000),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      prereq.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                prereq.description,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Color(0xFF4A5568),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<PrerequisiteConcept> _parsePrerequisites(String content) {
    final prerequisites = <PrerequisiteConcept>[];
    final lines = content.split('\n');
    
    PrerequisiteConcept? current;
    
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('**') && line.endsWith('**')) {
        if (current != null) {
          prerequisites.add(current);
        }
        current = PrerequisiteConcept(
          title: line.replaceAll('**', '').trim(),
          description: '',
        );
      } else if (current != null) {
        current.description += line + ' ';
      }
    }

    if (current != null) {
      prerequisites.add(current);
    }

    return prerequisites;
  }
}

/// Industry Insights Widget - Real-world connections
class IndustryInsightsWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const IndustryInsightsWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final insights = _parseInsights(content);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE0F2F1),
            const Color(0xFFE0F7FA),
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [const Color(0xFF26A69A), const Color(0xFF26C6DA)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.business_center,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Industry Insights',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Beyond the classroom—real-world connection',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF14B8A6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Insights
              ...insights.map((insight) => _buildInsightCard(insight)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard(IndustryInsight insight) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF4DB6AC), const Color(0xFF4DD0E1)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  insight.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Color(0xFF2D3748),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<IndustryInsight> _parseInsights(String content) {
    final insights = <IndustryInsight>[];
    final lines = content.split('\n');
    
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;
      
      if (line.startsWith('-')) {
        insights.add(IndustryInsight(
          description: line.substring(1).trim(),
        ));
      } else {
        insights.add(IndustryInsight(
          description: line,
        ));
      }
    }

    return insights;
  }
}

/// Good to Know Widget
class GoodToKnowWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const GoodToKnowWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final points = _parseGoodToKnow(content);

    return Container(
      color: const Color(0xFFE8F5E9),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF81C784), width: 2),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: const Color(0xFF388E3C), size: 32),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Good to Know',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ...points.map((point) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check, color: const Color(0xFF43A047), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            point,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _parseGoodToKnow(String content) {
    return content.split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim().replaceFirst(RegExp(r'^-\s*'), ''))
        .toList();
  }
}

/// Default Content Widget - Fallback for any content type
class DefaultContentWidget extends StatelessWidget {
  final String content;
  final String chapterTitle;

  const DefaultContentWidget({
    Key? key,
    required this.content,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              chapterTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Text(
                content,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data models
class ContentSection {
  String title;
  List<String> points;

  ContentSection({
    required this.title,
    required this.points,
  });
}

class ReadModeSection {
  String title;
  String keyIdea;
  String definition;
  String explanation;
  String example;
  String realLife;
  String tryYourself;

  ReadModeSection({
    required this.title,
    this.keyIdea = '',
    this.definition = '',
    this.explanation = '',
    this.example = '',
    this.realLife = '',
    this.tryYourself = '',
  });
}

class MustKnowPoint {
  String title;
  String content;
  List<String> subPoints;

  MustKnowPoint({
    required this.title,
    required this.content,
    required this.subPoints,
  });
}

class PrerequisiteConcept {
  String title;
  String description;

  PrerequisiteConcept({
    required this.title,
    required this.description,
  });
}

class IndustryInsight {
  String description;

  IndustryInsight({
    required this.description,
  });
}
