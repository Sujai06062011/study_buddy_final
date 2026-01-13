// FILE: lib/services/chapter_content_service.dart
// COMPLETE: Firebase + Cache + Local Fallback + All Methods (Quiz, Plus Points, AI Mode)

import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ChapterContentService {
  // Feature flag - set to false to disable Firebase temporarily
  static const bool USE_FIREBASE = true;
  
  // Cache duration - 24 hours
  static const Duration CACHE_DURATION = Duration(hours: 24);

  /// Map subject codes to Firebase folder names
  static String _getSubjectFolder(String subject) {
    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final subjectMap = {
      'SCI': 'science',
      'MATH': 'math',
      'ENG': 'english',
      'SST': 'social',
      'HIN': 'hindi',
      'COMP': 'computer',
    };
    
    return subjectMap[subjectCode] ?? subject.toLowerCase();
  }

  /// Main method to get section content
  /// Tries: Cache → Firebase → Local Assets (fallback)
  static Future<String?> getSectionContent({
    required int grade,
    required String subject,
    required int chapterNumber,
    required String sectionKey,
  }) async {
    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final chapterStr = chapterNumber.toString().padLeft(2, '0');
    print('📖 Loading: G${grade}_${subjectCode}_CH${chapterStr}.json, Section: $sectionKey');

    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    
    try {
      // STEP 1: Try cache first (fastest)
      if (USE_FIREBASE) {
        final cached = await _loadFromCache(cacheKey);
        if (cached != null) {
          print('✅ Loaded from cache');
          return _extractSection(cached, sectionKey);
        }
      }

      // STEP 2: Try Firebase (fresh content)
      if (USE_FIREBASE) {
        final fromFirebase = await _fetchFromFirebase(grade, subjectCode, chapterNumber);
        if (fromFirebase != null) {
          print('✅ Loaded from Firebase');
          await _saveToCache(cacheKey, fromFirebase);
          return _extractSection(fromFirebase, sectionKey);
        }
      }
    } catch (e) {
      print('⚠️ Firebase/Cache error: $e');
    }

    // STEP 3: Fallback to local assets (backup)
    print('📱 Loading from local assets (fallback)');
    return await _loadFromLocalAssets(grade, subjectCode, chapterNumber, sectionKey);
  }

  /// Fetch content from Firebase Storage
  static Future<String?> _fetchFromFirebase(
    int grade,
    String subjectCode,
    int chapterNumber,
  ) async {
    try {
      final storage = FirebaseStorage.instance;
      
      // Match your Firebase structure: /content/g7/science/G7_SCI_CH01.json
      final gradeFolder = 'g${grade}';
      final subjectFolder = _getSubjectFolder(subjectCode);
      final fileName = 'G${grade}_${subjectCode}_CH${chapterNumber.toString().padLeft(2, '0')}.json';
      final path = 'content/$gradeFolder/$subjectFolder/$fileName';
      
      print('🔥 Fetching from Firebase: $path');
      
      // Get download URL
      final ref = storage.ref(path);
      final url = await ref.getDownloadURL().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⏱️ Firebase timeout');
          throw Exception('Firebase timeout');
        },
      );
      
      // Download content
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('⏱️ Download timeout');
          throw Exception('Download timeout');
        },
      );
      
      if (response.statusCode == 200) {
        return response.body;
      } else {
        print('❌ Firebase download failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Firebase fetch error: $e');
      return null;
    }
  }

  /// Load content from cache
  static Future<String?> _loadFromCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final content = prefs.getString(key);
      if (content == null) return null;
      
      final timestamp = prefs.getInt('${key}_timestamp');
      if (timestamp == null) return null;
      
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      
      if (now.difference(cacheTime) > CACHE_DURATION) {
        print('🗑️ Cache expired, clearing');
        await prefs.remove(key);
        await prefs.remove('${key}_timestamp');
        return null;
      }
      
      print('💾 Cache valid (${now.difference(cacheTime).inHours}h old)');
      return content;
    } catch (e) {
      print('❌ Cache load error: $e');
      return null;
    }
  }

  /// Save content to cache
  static Future<void> _saveToCache(String key, String content) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, content);
      await prefs.setInt('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
      print('💾 Saved to cache');
    } catch (e) {
      print('⚠️ Cache save error: $e');
    }
  }

  /// Load content from local assets (fallback)
  static Future<String?> _loadFromLocalAssets(
    int grade,
    String subjectCode,
    int chapterNumber,
    String sectionKey,
  ) async {
    try {
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      final jsonString = await rootBundle.loadString(filePath);
      return _extractSection(jsonString, sectionKey);
    } catch (e) {
      print('❌ Local asset error: $e');
      return null;
    }
  }

  /// Extract specific section from full JSON
  static String? _extractSection(String fullJson, String sectionKey) {
    try {
      final jsonData = json.decode(fullJson);
      final sectionData = jsonData['sections']?[sectionKey];
      
      if (sectionData == null) {
        print('❌ Section not found: $sectionKey');
        print('📄 Available sections: ${jsonData['sections']?.keys.toList()}');
        return null;
      }

      print('📖 Loading section: $sectionKey');
      print('📦 Section data type: ${sectionData['type']}');
      
      final sectionJson = json.encode(sectionData);
      print('✅ Loaded section: ${sectionJson.length} characters');
      
      return sectionJson;
    } catch (e) {
      print('❌ Section extraction error: $e');
      return null;
    }
  }

  /// Get quiz questions
  static Future<List<Map<String, dynamic>>?> getQuizQuestions({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    print('📝 Loading quiz questions: G$grade, $subject, Chapter $chapterNumber');

    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    String? fullJson;

    try {
      // Try cache first
      if (USE_FIREBASE) {
        fullJson = await _loadFromCache(cacheKey);
      }

      // Try Firebase if cache miss
      if (fullJson == null && USE_FIREBASE) {
        fullJson = await _fetchFromFirebase(grade, subjectCode, chapterNumber);
        if (fullJson != null) {
          await _saveToCache(cacheKey, fullJson);
        }
      }

      // Fallback to local assets
      if (fullJson == null) {
        final chapterStr = chapterNumber.toString().padLeft(2, '0');
        final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
        fullJson = await rootBundle.loadString(filePath);
      }

      // Extract quiz questions
      final jsonData = json.decode(fullJson);
      final quizData = jsonData['sections']?['quiz'];
      
      if (quizData == null) {
        print('❌ Quiz section not found in file');
        return null;
      }

      final questions = quizData['questions'] as List?;
      if (questions == null || questions.isEmpty) {
        print('❌ No questions found in quiz');
        return null;
      }

      // Convert to required format
      final quizQuestions = questions.map((q) {
        final optionsMap = <String, String>{};
        final optionsList = q['options'] as List;
        
        for (var option in optionsList) {
          optionsMap[option['key']] = option['text'];
        }
        
        return {
          'id': q['id'],
          'question': q['question_text'],
          'options': optionsMap,
          'correct_answer': q['correct_answer'],
          'explanation': q['explanation'],
          'difficulty': q['difficulty'],
          'concept': q['concept'],
        };
      }).toList();

      print('✅ Loaded ${quizQuestions.length} quiz questions');
      return quizQuestions;
    } catch (e) {
      print('❌ Error loading quiz questions: $e');
      return null;
    }
  }

  /// Get plus points topics
  static Future<List<Map<String, dynamic>>?> getPlusPointsTopics({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    print('⭐ Loading plus points topics: G$grade, $subject, Chapter $chapterNumber');

    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    String? fullJson;

    try {
      // Try cache first
      if (USE_FIREBASE) {
        fullJson = await _loadFromCache(cacheKey);
      }

      // Try Firebase if cache miss
      if (fullJson == null && USE_FIREBASE) {
        fullJson = await _fetchFromFirebase(grade, subjectCode, chapterNumber);
        if (fullJson != null) {
          await _saveToCache(cacheKey, fullJson);
        }
      }

      // Fallback to local assets
      if (fullJson == null) {
        final chapterStr = chapterNumber.toString().padLeft(2, '0');
        final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
        fullJson = await rootBundle.loadString(filePath);
      }

      // Extract plus points topics
      final jsonData = json.decode(fullJson);
      final plusPointsData = jsonData['sections']?['plus_points'];
      
      if (plusPointsData == null) {
        print('❌ Plus Points section not found in file');
        return null;
      }

      final items = plusPointsData['items'] as List?;
      if (items == null || items.isEmpty) {
        print('❌ No topics found in Plus Points');
        return null;
      }

      // Convert to required format
      final topics = items.map((item) {
        final content = item['content'] as Map<String, dynamic>?;
        
        return {
          'id': item['id'],
          'title': item['title'],
          'summary': content?['summary'] ?? '',
          'key_facts': content?['key_facts'] ?? [],
          'common_mistake': content?['common_mistake'] ?? '',
          'ai_enabled': item['ai_enabled'] ?? false,
          'evaluation_ready': item['evaluation_ready'] ?? false,
        };
      }).toList();

      print('✅ Loaded ${topics.length} plus points topics');
      return topics;
    } catch (e) {
      print('❌ Error loading plus points topics: $e');
      return null;
    }
  }

  /// Get AI Mode chips
  static Future<List<Map<String, dynamic>>?> getAIModeChips({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    print('🤖 Loading AI chips: G$grade, $subject, Chapter $chapterNumber');

    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    String? fullJson;

    try {
      // Try cache first
      if (USE_FIREBASE) {
        fullJson = await _loadFromCache(cacheKey);
      }

      // Try Firebase if cache miss
      if (fullJson == null && USE_FIREBASE) {
        fullJson = await _fetchFromFirebase(grade, subjectCode, chapterNumber);
        if (fullJson != null) {
          await _saveToCache(cacheKey, fullJson);
        }
      }

      // Fallback to local assets
      if (fullJson == null) {
        final chapterStr = chapterNumber.toString().padLeft(2, '0');
        final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
        fullJson = await rootBundle.loadString(filePath);
      }

      // Extract chips
      final jsonData = json.decode(fullJson);
      final chipsData = jsonData['sections']?['chips'];
      
      if (chipsData == null) {
        print('❌ AI Mode not found in file');
        return null;
      }

      final chips = chipsData['items'] as List?;
      if (chips == null) {
        print('❌ No chips found');
        return null;
      }

      print('✅ Loaded ${chips.length} AI chips');
      return chips.cast<Map<String, dynamic>>();
    } catch (e) {
      print('❌ Error loading AI chips: $e');
      return null;
    }
  }

  /// Clear all cache (useful for testing or settings)
  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('content_'));
      for (var key in keys) {
        await prefs.remove(key);
        await prefs.remove('${key}_timestamp');
      }
      print('🗑️ Cache cleared');
    } catch (e) {
      print('❌ Cache clear error: $e');
    }
  }

  /// Force refresh from Firebase (bypass cache)
  static Future<String?> forceRefresh({
    required int grade,
    required String subject,
    required int chapterNumber,
    required String sectionKey,
  }) async {
    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cacheKey);
    await prefs.remove('${cacheKey}_timestamp');
    
    return await getSectionContent(
      grade: grade,
      subject: subject,
      chapterNumber: chapterNumber,
      sectionKey: sectionKey,
    );
  }

  /// Check if content is cached
  static Future<bool> isCached({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
    final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
    final cached = await _loadFromCache(cacheKey);
    return cached != null;
  }

  /// Get cache age in hours
  static Future<int?> getCacheAge({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
      final cacheKey = 'content_G${grade}_${subjectCode}_CH${chapterNumber}_v1';
      final prefs = await SharedPreferences.getInstance();
      final timestamp = prefs.getInt('${cacheKey}_timestamp');
      
      if (timestamp == null) return null;
      
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      
      return now.difference(cacheTime).inHours;
    } catch (e) {
      return null;
    }
  }

  /// Check if content exists for a chapter
  static Future<bool> hasContent({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      await rootBundle.loadString(filePath);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get all available sections for a chapter
  static Future<List<String>> getAvailableSections({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      final sections = jsonData['sections'] as Map<String, dynamic>?;
      return sections?.keys.toList() ?? [];
    } catch (e) {
      print('Error getting sections: $e');
      return [];
    }
  }

  /// Get chapter metadata
  static Future<Map<String, dynamic>?> getChapterMetadata({
    required int grade,
    required String subject,
    required int chapterNumber,
  }) async {
    try {
      final subjectCode = subject.length >= 3 ? subject.substring(0, 3).toUpperCase() : subject.toUpperCase();
      final chapterStr = chapterNumber.toString().padLeft(2, '0');
      final filePath = 'assets/content/G${grade}_${subjectCode}_CH${chapterStr}.json';
      
      final jsonString = await rootBundle.loadString(filePath);
      final jsonData = json.decode(jsonString);
      
      return jsonData['metadata'] as Map<String, dynamic>?;
    } catch (e) {
      print('Error getting metadata: $e');
      return null;
    }
  }
}
