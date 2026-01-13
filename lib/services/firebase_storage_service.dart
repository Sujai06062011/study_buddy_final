// FILE: lib/services/firebase_storage_service.dart

import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'test_manager.dart';
import 'dart:math';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get question bank path in Firebase Storage
  String _getQuestionBankPath(String subject, String chapterId) {
    final grade = '7'; // Can be made dynamic later
    return 'question_banks/Grade $grade/$subject/G${grade}_${_getSubjectCode(subject)}_CH${chapterId.padLeft(2, '0')}_QBK.json';
  }

  // Get subject code
  String _getSubjectCode(String subject) {
    switch (subject) {
      case 'Science':
        return 'SCI';
      case 'Mathematics':
        return 'MAT';
      case 'English':
        return 'ENG';
      case 'Social Studies':
        return 'SS';
      default:
        return subject.substring(0, 3).toUpperCase();
    }
  }

  // Load question bank from Firebase Storage
  Future<Map<String, dynamic>?> loadQuestionBank(
    String subject,
    String chapterId,
  ) async {
    try {
      final filePath = _getQuestionBankPath(subject, chapterId);
      print('📚 Loading from Storage: $filePath');
      
      final ref = _storage.ref().child(filePath);
      
      // Get download URL and fetch via HTTP (works better on web)
      try {
        final url = await ref.getDownloadURL();
        print('🔗 Download URL obtained: ${url.substring(0, 50)}...');
        
        // Use HTTP package to download (more reliable for web)
        final response = await _fetchFromUrl(url);
        
        if (response != null) {
          // Parse JSON
          final jsonData = jsonDecode(response) as Map<String, dynamic>;
          
          print('✅ Question bank loaded successfully from Storage');
          return jsonData;
        }
      } catch (e) {
        print('⚠️  URL method failed, trying getData(): $e');
        
        // Fallback to getData() for non-web platforms
        final data = await ref.getData();
        
        if (data != null) {
          // Convert bytes to string
          final jsonString = utf8.decode(data);
          
          // Parse JSON
          final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
          
          print('✅ Question bank loaded successfully from Storage (getData)');
          return jsonData;
        }
      }
      
      print('❌ File not found in Storage: $filePath');
      return null;
    } catch (e) {
      print('❌ Error loading from Storage: $e');
      return null;
    }
  }
  
  // Fetch data from URL (for web compatibility)
  Future<String?> _fetchFromUrl(String url) async {
    try {
      print('🌐 Fetching via HTTP...');
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        print('✅ HTTP fetch successful');
        return response.body;
      } else {
        print('❌ HTTP error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ URL fetch error: $e');
      return null;
    }
  }

  // Load questions for test with specific question types and counts
  Future<List<TestQuestion>> loadTestQuestions({
    required String subject,
    required List<String> chapterIds,
    required QuestionTypes questionTypes,
  }) async {
    print('\n🚀 Starting to load test questions from Firebase Storage...');
    print('Subject: $subject');
    print('Chapters: ${chapterIds.join(", ")}');
    
    List<TestQuestion> allQuestions = [];
    int questionId = 1;

    // Load all chapter question banks
    List<Map<String, dynamic>> allChapterBanks = [];
    
    for (String chapterId in chapterIds) {
      print('\n📖 Loading Chapter $chapterId...');
      final questionBank = await loadQuestionBank(subject, chapterId);
      if (questionBank != null) {
        allChapterBanks.add(questionBank);
        print('✅ Chapter $chapterId loaded');
      } else {
        print('⚠️  Chapter $chapterId not found in Storage');
      }
    }

    if (allChapterBanks.isEmpty) {
      print('❌ No question banks found for selected chapters');
      throw Exception('No question banks found for selected chapters');
    }

    print('\n📊 Question banks loaded: ${allChapterBanks.length}');

    // Extract MCQ questions
    if (questionTypes.mcqEnabled && questionTypes.mcqCount > 0) {
      print('\n🔵 Loading ${questionTypes.mcqCount} MCQ questions...');
      final mcqQuestions = _extractQuestions(
        allChapterBanks,
        'mcq',
        questionTypes.mcqCount,
        questionId,
      );
      allQuestions.addAll(mcqQuestions);
      questionId += mcqQuestions.length;
      print('✅ Loaded ${mcqQuestions.length} MCQ questions');
    }

    // Extract Fill in the Blanks questions
    if (questionTypes.fillInBlanksEnabled && questionTypes.fillInBlanksCount > 0) {
      print('\n🟢 Loading ${questionTypes.fillInBlanksCount} Fill in the Blanks questions...');
      final fibQuestions = _extractQuestions(
        allChapterBanks,
        'fill_in_the_blanks',
        questionTypes.fillInBlanksCount,
        questionId,
      );
      allQuestions.addAll(fibQuestions);
      questionId += fibQuestions.length;
      print('✅ Loaded ${fibQuestions.length} Fill in the Blanks questions');
    }

    // Extract One Word/Mark questions
    if (questionTypes.oneWordEnabled && questionTypes.oneWordCount > 0) {
      print('\n🟡 Loading ${questionTypes.oneWordCount} One Word questions...');
      final owQuestions = _extractQuestions(
        allChapterBanks,
        'one_mark',
        questionTypes.oneWordCount,
        questionId,
      );
      allQuestions.addAll(owQuestions);
      questionId += owQuestions.length;
      print('✅ Loaded ${owQuestions.length} One Word questions');
    }

    // Extract Short Answer questions
    if (questionTypes.shortAnswerEnabled && questionTypes.shortAnswerCount > 0) {
      print('\n🔴 Loading ${questionTypes.shortAnswerCount} Short Answer questions...');
      final saQuestions = _extractQuestions(
        allChapterBanks,
        'short_answer',
        questionTypes.shortAnswerCount,
        questionId,
      );
      allQuestions.addAll(saQuestions);
      questionId += saQuestions.length;
      print('✅ Loaded ${saQuestions.length} Short Answer questions');
    }

    print('\n✨ Total questions loaded: ${allQuestions.length}');
    return allQuestions;
  }

  // Extract random questions from all chapters for a specific question type
  List<TestQuestion> _extractQuestions(
    List<Map<String, dynamic>> allChapterBanks,
    String questionType,
    int count,
    int startingId,
  ) {
    List<Map<String, dynamic>> allQuestions = [];

    // Collect all questions of this type from all chapters
    for (var chapterBank in allChapterBanks) {
      if (chapterBank['question_bank'] != null &&
          chapterBank['question_bank'][questionType] != null) {
        List<dynamic> questions = chapterBank['question_bank'][questionType];
        
        final metadata = chapterBank['metadata'];
        final chapterCode = metadata['chapter_code'] ?? '';
        final chapterTitle = metadata['chapter_title'] ?? 'Unknown Chapter';
        final chapterId = chapterCode.replaceAll('CH', '').replaceAll('0', '');

        // Add chapter info to each question
        for (var question in questions) {
          Map<String, dynamic> questionWithMeta = Map.from(question);
          questionWithMeta['chapter_id'] = chapterId;
          questionWithMeta['chapter_title'] = chapterTitle;
          allQuestions.add(questionWithMeta);
        }
      }
    }

    if (allQuestions.isEmpty) {
      print('⚠️  No questions found for type: $questionType');
      return [];
    }

    // Shuffle questions
    allQuestions.shuffle(Random());

    // Take requested count (or all if less available)
    final questionsToUse = allQuestions.take(count).toList();

    // Convert to TestQuestion objects
    return _convertToTestQuestions(questionsToUse, questionType, startingId);
  }

  // Convert Storage questions to TestQuestion objects
  List<TestQuestion> _convertToTestQuestions(
    List<Map<String, dynamic>> questions,
    String questionType,
    int startingId,
  ) {
    List<TestQuestion> testQuestions = [];
    int currentId = startingId;

    for (var q in questions) {
      final chapterId = q['chapter_id'] ?? '1';
      final chapterTitle = q['chapter_title'] ?? 'Unknown';

      if (questionType == 'mcq') {
        // MCQ questions
        final options = q['options'] as Map<String, dynamic>?;
        final correctAnswer = q['correct_answer'] as String?;

        if (options != null && correctAnswer != null) {
          testQuestions.add(TestQuestion(
            id: currentId++,
            type: 'mcq',
            question: q['question'] ?? '',
            options: [
              options['A']?.toString() ?? '',
              options['B']?.toString() ?? '',
              options['C']?.toString() ?? '',
              options['D']?.toString() ?? '',
            ],
            correctAnswer: options[correctAnswer]?.toString() ?? '',
            chapter: chapterId,
            chapterTitle: chapterTitle,
          ));
        }
      } else if (questionType == 'fill_in_the_blanks') {
        // Fill in the Blanks questions
        testQuestions.add(TestQuestion(
          id: currentId++,
          type: 'fillInBlanks',
          question: q['question'] ?? '',
          correctAnswer: q['answer']?.toString() ?? '',
          chapter: chapterId,
          chapterTitle: chapterTitle,
        ));
      } else if (questionType == 'one_mark') {
        // One Word/Mark questions
        testQuestions.add(TestQuestion(
          id: currentId++,
          type: 'oneWord',
          question: q['question'] ?? '',
          correctAnswer: '', // May not have answer in JSON
          chapter: chapterId,
          chapterTitle: chapterTitle,
        ));
      } else if (questionType == 'short_answer') {
        // Short Answer questions
        testQuestions.add(TestQuestion(
          id: currentId++,
          type: 'shortAnswer',
          question: q['question'] ?? '',
          correctAnswer: '', // May not have answer in JSON
          chapter: chapterId,
          chapterTitle: chapterTitle,
        ));
      }
    }

    return testQuestions;
  }

  // Get available question counts for chapters
  Future<Map<String, int>> getAvailableQuestionCounts(
    String subject,
    List<String> chapterIds,
  ) async {
    Map<String, int> counts = {
      'mcq': 0,
      'fill_in_the_blanks': 0,
      'one_mark': 0,
      'short_answer': 0,
    };

    for (String chapterId in chapterIds) {
      final questionBank = await loadQuestionBank(subject, chapterId);
      if (questionBank != null && questionBank['question_bank'] != null) {
        final qb = questionBank['question_bank'] as Map<String, dynamic>;
        
        final mcqList = qb['mcq'] as List?;
        final fibList = qb['fill_in_the_blanks'] as List?;
        final omList = qb['one_mark'] as List?;
        final saList = qb['short_answer'] as List?;
        
        counts['mcq'] = (counts['mcq'] ?? 0) + (mcqList?.length ?? 0);
        counts['fill_in_the_blanks'] = (counts['fill_in_the_blanks'] ?? 0) + (fibList?.length ?? 0);
        counts['one_mark'] = (counts['one_mark'] ?? 0) + (omList?.length ?? 0);
        counts['short_answer'] = (counts['short_answer'] ?? 0) + (saList?.length ?? 0);
      }
    }

    return counts;
  }

  // Get chapter metadata
  Future<ChapterMetadata?> getChapterMetadata(
    String subject,
    String chapterId,
  ) async {
    final questionBank = await loadQuestionBank(subject, chapterId);
    if (questionBank != null && questionBank['metadata'] != null) {
      return ChapterMetadata.fromJson(questionBank['metadata']);
    }
    return null;
  }
}

// Chapter Metadata Model
class ChapterMetadata {
  final int grade;
  final String subject;
  final String chapterCode;
  final String chapterTitle;
  final List<String> subtopics;
  final int totalQuestions;

  ChapterMetadata({
    required this.grade,
    required this.subject,
    required this.chapterCode,
    required this.chapterTitle,
    required this.subtopics,
    required this.totalQuestions,
  });

  factory ChapterMetadata.fromJson(Map<String, dynamic> json) {
    return ChapterMetadata(
      grade: json['grade'] ?? 0,
      subject: json['subject'] ?? '',
      chapterCode: json['chapter_code'] ?? '',
      chapterTitle: json['chapter_title'] ?? '',
      subtopics: List<String>.from(json['subtopics'] ?? []),
      totalQuestions: json['total_questions'] ?? 0,
    );
  }
}
