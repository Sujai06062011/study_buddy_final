// FILE: lib/services/tavus_api_service.dart
// Tavus AI Teacher Integration Service
// Works with Firebase Cloud Functions

import 'dart:convert';
import 'package:http/http.dart' as http;

class TavusApiService {
  // CONFIGURATION: Switch between local and Firebase
  static const bool USE_FIREBASE = true;  // Set to false for local testing
  
  // Local server URL (for development/testing)
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  // Firebase Cloud Function URL
  // TODO: Replace with your actual Firebase function URL after deployment
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  
  // Select URL based on configuration
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  static String get ENDPOINT => USE_FIREBASE ? '/create_tavus_lesson' : '/tavus/create';
  
  /// Creates a Tavus video lesson for a specific chapter
  /// Returns the conversation URL to join the video call
  static Future<TavusLessonResponse> createLesson({
    required String subject,
    required int chapterNumber,
    required String chapterTitle,
    required String studentName,
    required int grade,
  }) async {
    try {
      final requestBody = {
        "grade": grade,
        "subject": subject,
        "chapter_number": chapterNumber,
        "chapter_title": chapterTitle,
        "student_name": studentName,
      };

      final fullUrl = '$BASE_URL$ENDPOINT';
      print('🎓 Tavus API Mode: ${USE_FIREBASE ? "FIREBASE" : "LOCAL"}');
      print('📡 Creating lesson at: $fullUrl');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 API Response Status: ${response.statusCode}');
      print('📄 API Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return TavusLessonResponse.fromJson(data);
      } else {
        throw Exception('Failed to create lesson: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error creating Tavus lesson: $e');
      throw Exception('Error creating Tavus lesson: $e');
    }
  }

  /// Ends an active Tavus conversation
  static Future<bool> endLesson({
    required String conversationId,
  }) async {
    try {
      final requestBody = {
        "conversation_id": conversationId,
      };

      final fullUrl = '$BASE_URL${USE_FIREBASE ? "/end_tavus_lesson" : "/tavus/end"}';
      print('🛑 Ending lesson: $conversationId');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 End Lesson Status: ${response.statusCode}');

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error ending lesson: $e');
      return false;
    }
  }

  /// Checks conversation status
  static Future<ConversationStatus?> getConversationStatus({
    required String conversationId,
  }) async {
    try {
      final fullUrl = '$BASE_URL${USE_FIREBASE ? "/get_tavus_status" : "/tavus/status"}';
      
      final response = await http.get(
        Uri.parse('$fullUrl?conversation_id=$conversationId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return ConversationStatus.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error getting status: $e');
      return null;
    }
  }

  /// Mock lesson creation for testing (when backend is not ready)
  static Future<TavusLessonResponse> createLessonMock({
    required String subject,
    required int chapterNumber,
    required String chapterTitle,
    required String studentName,
    required int grade,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    print('🎭 Mock Tavus Lesson Creation');
    print('Student: $studentName');
    print('Chapter: $chapterTitle ($subject Grade $grade Ch $chapterNumber)');

    // Return mock response
    return TavusLessonResponse(
      conversationUrl: 'https://tavus.daily.co/mock-demo-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: 'mock-${DateTime.now().millisecondsSinceEpoch}',
      personaId: 'p5dc087cecb7',
      replicaId: 'r4317e64d25a',
      status: 'active',
      message: 'Mock lesson created successfully',
    );
  }
}

/// Model class for Tavus Lesson Response
class TavusLessonResponse {
  final String conversationUrl;
  final String conversationId;
  final String? personaId;
  final String? replicaId;
  final String status;
  final String? message;

  TavusLessonResponse({
    required this.conversationUrl,
    required this.conversationId,
    this.personaId,
    this.replicaId,
    required this.status,
    this.message,
  });

  factory TavusLessonResponse.fromJson(Map<String, dynamic> json) {
    return TavusLessonResponse(
      conversationUrl: json['conversation_url'] as String,
      conversationId: json['conversation_id'] as String,
      personaId: json['persona_id'] as String?,
      replicaId: json['replica_id'] as String?,
      status: json['status'] as String? ?? 'active',
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversation_url': conversationUrl,
      'conversation_id': conversationId,
      'persona_id': personaId,
      'replica_id': replicaId,
      'status': status,
      'message': message,
    };
  }
}

/// Model class for Conversation Status
class ConversationStatus {
  final String conversationId;
  final String status;
  final int? duration;
  final DateTime? startedAt;
  final DateTime? endedAt;

  ConversationStatus({
    required this.conversationId,
    required this.status,
    this.duration,
    this.startedAt,
    this.endedAt,
  });

  factory ConversationStatus.fromJson(Map<String, dynamic> json) {
    return ConversationStatus(
      conversationId: json['conversation_id'] as String,
      status: json['status'] as String,
      duration: json['duration'] as int?,
      startedAt: json['started_at'] != null 
          ? DateTime.parse(json['started_at']) 
          : null,
      endedAt: json['ended_at'] != null 
          ? DateTime.parse(json['ended_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversation_id': conversationId,
      'status': status,
      'duration': duration,
      'started_at': startedAt?.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
    };
  }
}
