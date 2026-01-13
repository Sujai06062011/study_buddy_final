import 'package:flutter/material.dart';

/// Theme configuration for Study Buddy content display
class StudyBuddyTheme {
  // Color schemes for different content types
  static const Map<String, ColorScheme> contentTypeColors = {
    'simple_overview': ColorScheme(
      primary: Colors.blue,
      primaryLight: Color(0xFFE3F2FD),
      primaryDark: Color(0xFF1565C0),
    ),
    'read_mode': ColorScheme(
      primary: Colors.deepPurple,
      primaryLight: Color(0xFFEDE7F6),
      primaryDark: Color(0xFF4527A0),
    ),
    'must_know': ColorScheme(
      primary: Colors.red,
      primaryLight: Color(0xFFFFEBEE),
      primaryDark: Color(0xFFC62828),
    ),
    'good_to_know': ColorScheme(
      primary: Colors.green,
      primaryLight: Color(0xFFE8F5E9),
      primaryDark: Color(0xFF2E7D32),
    ),
    'pre_requisite': ColorScheme(
      primary: Colors.amber,
      primaryLight: Color(0xFFFFF8E1),
      primaryDark: Color(0xFFF57F17),
    ),
    'industry_insights': ColorScheme(
      primary: Colors.teal,
      primaryLight: Color(0xFFE0F2F1),
      primaryDark: Color(0xFF00796B),
    ),
  };

  // Typography scale
  static const double h1Size = 28.0;
  static const double h2Size = 24.0;
  static const double h3Size = 20.0;
  static const double h4Size = 18.0;
  static const double bodySize = 16.0;
  static const double smallSize = 14.0;
  static const double tinySize = 12.0;

  // Spacing scale
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 12.0;
  static const double spaceLG = 16.0;
  static const double spaceXL = 20.0;
  static const double spaceXXL = 24.0;

  // Border radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;

  // Text styles
  static TextStyle headingStyle({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
  }) {
    return TextStyle(
      fontSize: fontSize ?? h2Size,
      fontWeight: fontWeight ?? FontWeight.bold,
      color: color ?? const Color(0xFF1A1A1A),
      height: 1.3,
    );
  }

  static TextStyle bodyStyle({
    double? fontSize,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontSize: fontSize ?? bodySize,
      color: color ?? const Color(0xFF4A5568),
      height: height ?? 1.6,
    );
  }

  static TextStyle captionStyle({
    Color? color,
  }) {
    return TextStyle(
      fontSize: smallSize,
      color: color ?? const Color(0xFF9CA3AF),
    );
  }

  // Box shadows
  static List<BoxShadow> cardShadow({Color? color, double? opacity}) {
    return [
      BoxShadow(
        color: (color ?? Colors.black).withOpacity(opacity ?? 0.05),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> elevatedShadow({required Color color}) {
    return [
      BoxShadow(
        color: color.withOpacity(0.3),
        blurRadius: 15,
        offset: const Offset(0, 5),
      ),
    ];
  }

  // Gradient generators
  static LinearGradient primaryGradient(Color color) {
    return LinearGradient(
      colors: [color, _darken(color, 0.2)],
    );
  }

  static LinearGradient backgroundGradient(Color color) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        _lighten(color, 0.4),
        _lighten(color, 0.3),
      ],
    );
  }

  // Color utilities
  static Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  static Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}

class ColorScheme {
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;

  const ColorScheme({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
  });
}

/// Content parser utilities
class ContentParser {
  /// Parse markdown-style content into structured data
  static List<ParsedSection> parseMarkdown(String content) {
    final sections = <ParsedSection>[];
    final lines = content.split('\n');
    
    ParsedSection? currentSection;
    String? currentField;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      // Detect headers (**, ##, or ###)
      if (_isHeader(line)) {
        if (currentSection != null) {
          sections.add(currentSection);
        }
        currentSection = ParsedSection(
          title: _cleanHeader(line),
          content: '',
          bullets: [],
          metadata: {},
        );
        currentField = null;
      }
      // Detect bullet points (-, *, •)
      else if (_isBullet(line)) {
        final bullet = _cleanBullet(line);
        if (currentSection != null) {
          currentSection.bullets.add(bullet);
        } else {
          currentSection = ParsedSection(
            title: '',
            content: '',
            bullets: [bullet],
            metadata: {},
          );
        }
      }
      // Detect metadata fields (Key:, **Key:**)
      else if (_isMetadataField(line)) {
        currentField = _extractFieldName(line);
        final value = _extractFieldValue(line);
        if (currentSection != null && currentField != null) {
          currentSection.metadata[currentField] = value;
        }
      }
      // Regular content
      else {
        if (currentSection == null) {
          currentSection = ParsedSection(
            title: '',
            content: line,
            bullets: [],
            metadata: {},
          );
        } else if (currentField != null && currentSection.metadata.containsKey(currentField)) {
          currentSection.metadata[currentField] = 
              currentSection.metadata[currentField]! + ' ' + line;
        } else {
          currentSection.content += (currentSection.content.isEmpty ? '' : ' ') + line;
        }
      }
    }

    if (currentSection != null) {
      sections.add(currentSection);
    }

    return sections;
  }

  static bool _isHeader(String line) {
    return line.startsWith('**') || 
           line.startsWith('##') || 
           line.startsWith('###');
  }

  static String _cleanHeader(String line) {
    return line
        .replaceAll('**', '')
        .replaceAll('###', '')
        .replaceAll('##', '')
        .replaceAll(':', '')
        .trim();
  }

  static bool _isBullet(String line) {
    return line.startsWith('-') || 
           line.startsWith('*') || 
           line.startsWith('•');
  }

  static String _cleanBullet(String line) {
    return line.replaceFirst(RegExp(r'^[-*•]\s*'), '').trim();
  }

  static bool _isMetadataField(String line) {
    return line.contains(':') && 
           (line.startsWith('**') || line[0].toUpperCase() == line[0]);
  }

  static String? _extractFieldName(String line) {
    final match = RegExp(r'\*\*(.+?)\*\*:').firstMatch(line);
    if (match != null) {
      return match.group(1);
    }
    final parts = line.split(':');
    if (parts.length >= 2) {
      return parts[0].trim();
    }
    return null;
  }

  static String _extractFieldValue(String line) {
    final parts = line.split(':');
    if (parts.length >= 2) {
      return parts.sublist(1).join(':').trim();
    }
    return '';
  }

  /// Extract numbered points (1., 2., 3., etc.)
  static List<NumberedPoint> extractNumberedPoints(String content) {
    final points = <NumberedPoint>[];
    final lines = content.split('\n');
    
    NumberedPoint? currentPoint;
    
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      final match = RegExp(r'^(\d+)\.\s*(.+)').firstMatch(line);
      if (match != null) {
        if (currentPoint != null) {
          points.add(currentPoint);
        }
        currentPoint = NumberedPoint(
          number: int.parse(match.group(1)!),
          content: match.group(2)!,
          subPoints: [],
        );
      } else if (line.startsWith('-') || line.startsWith('•')) {
        if (currentPoint != null) {
          currentPoint.subPoints.add(_cleanBullet(line));
        }
      } else if (currentPoint != null) {
        currentPoint.content += ' ' + line;
      }
    }

    if (currentPoint != null) {
      points.add(currentPoint);
    }

    return points;
  }

  /// Extract key-value pairs
  static Map<String, String> extractKeyValues(String content) {
    final result = <String, String>{};
    final lines = content.split('\n');

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.contains(':')) {
        final parts = line.split(':');
        if (parts.length >= 2) {
          final key = parts[0].replaceAll('**', '').trim();
          final value = parts.sublist(1).join(':').trim();
          result[key] = value;
        }
      }
    }

    return result;
  }
}

/// Data models for parsed content
class ParsedSection {
  final String title;
  String content;
  final List<String> bullets;
  final Map<String, String> metadata;

  ParsedSection({
    required this.title,
    required this.content,
    required this.bullets,
    required this.metadata,
  });
}

class NumberedPoint {
  final int number;
  String content;
  final List<String> subPoints;

  NumberedPoint({
    required this.number,
    required this.content,
    required this.subPoints,
  });
}

/// Helper utilities
class ContentHelpers {
  /// Calculate estimated reading time
  static String calculateReadingTime(String content) {
    final wordCount = content.split(RegExp(r'\s+')).length;
    final minutes = (wordCount / 200).ceil(); // Average reading speed: 200 words/min
    return minutes == 1 ? '1 min read' : '$minutes mins read';
  }

  /// Highlight search terms in content
  static List<TextSpan> highlightSearchTerms(
    String content,
    String searchTerm, {
    Color highlightColor = Colors.yellow,
  }) {
    final spans = <TextSpan>[];
    final lowerContent = content.toLowerCase();
    final lowerSearch = searchTerm.toLowerCase();
    
    int lastIndex = 0;
    int index = lowerContent.indexOf(lowerSearch);
    
    while (index != -1) {
      if (index > lastIndex) {
        spans.add(TextSpan(
          text: content.substring(lastIndex, index),
          style: const TextStyle(color: Colors.black),
        ));
      }
      
      spans.add(TextSpan(
        text: content.substring(index, index + searchTerm.length),
        style: TextStyle(
          backgroundColor: highlightColor,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ));
      
      lastIndex = index + searchTerm.length;
      index = lowerContent.indexOf(lowerSearch, lastIndex);
    }
    
    if (lastIndex < content.length) {
      spans.add(TextSpan(
        text: content.substring(lastIndex),
        style: const TextStyle(color: Colors.black),
      ));
    }
    
    return spans;
  }

  /// Format large numbers
  static String formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }

  /// Extract first paragraph
  static String getFirstParagraph(String content) {
    final paragraphs = content.split('\n\n');
    return paragraphs.isNotEmpty ? paragraphs[0].trim() : '';
  }

  /// Count content elements
  static ContentStats getContentStats(String content) {
    final words = content.split(RegExp(r'\s+')).length;
    final characters = content.length;
    final lines = content.split('\n').length;
    final paragraphs = content.split('\n\n').where((p) => p.trim().isNotEmpty).length;
    
    return ContentStats(
      words: words,
      characters: characters,
      lines: lines,
      paragraphs: paragraphs,
      estimatedReadingMinutes: (words / 200).ceil(),
    );
  }

  /// Clean markdown formatting for plain text
  static String stripMarkdown(String content) {
    return content
        .replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'$1') // Bold
        .replaceAll(RegExp(r'\*(.+?)\*'), r'$1')     // Italic
        .replaceAll(RegExp(r'##+ '), '')              // Headers
        .replaceAll(RegExp(r'[-*•]\s*'), '')          // Bullets
        .trim();
  }
}

class ContentStats {
  final int words;
  final int characters;
  final int lines;
  final int paragraphs;
  final int estimatedReadingMinutes;

  ContentStats({
    required this.words,
    required this.characters,
    required this.lines,
    required this.paragraphs,
    required this.estimatedReadingMinutes,
  });
}

/// Icon mapping for content types
class ContentIcons {
  static const Map<String, IconData> contentTypeIcons = {
    'simple_overview': Icons.summarize,
    'read_mode': Icons.menu_book,
    'must_know': Icons.star,
    'good_to_know': Icons.info,
    'pre_requisite': Icons.school,
    'industry_insights': Icons.business_center,
  };

  static IconData getIcon(String contentType) {
    return contentTypeIcons[contentType] ?? Icons.description;
  }
}

/// Animation constants
class ContentAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 600);
  
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeInOut;
}

/// Responsive breakpoints
class ResponsiveBreakpoints {
  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isMediumScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1024;
  }

  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  static double getResponsivePadding(BuildContext context) {
    if (isLargeScreen(context)) return 32.0;
    if (isMediumScreen(context)) return 24.0;
    return 16.0;
  }

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    if (isSmallScreen(context)) return baseSize * 0.9;
    if (isLargeScreen(context)) return baseSize * 1.1;
    return baseSize;
  }
}
