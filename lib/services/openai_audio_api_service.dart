// FILE: lib/services/openai_audio_api_service.dart
// OpenAI Realtime Audio Teacher Integration Service
// Works with Firebase Cloud Functions - Mirrors tavus_api_service.dart structure

import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIAudioApiService {
  // CONFIGURATION: Switch between local and Firebase
  static const bool USE_FIREBASE = true;  // Set to false for local testing
  
  // Local server URL (for development/testing)
  static const String LOCAL_URL = 'http://127.0.0.1:5001/api';
  
  // Firebase Cloud Function URL
  static const String FIREBASE_URL = 'https://us-central1-studybudypoc.cloudfunctions.net';
  
  // Select URL based on configuration
  static String get BASE_URL => USE_FIREBASE ? FIREBASE_URL : LOCAL_URL;
  
  /// Creates an audio learning session for a specific chapter
  /// Returns session details to start the conversation
  static Future<AudioSessionResponse> createSession({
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

      final fullUrl = '$BASE_URL/create_audio_session';
      print('🎙️ Audio API Mode: ${USE_FIREBASE ? "FIREBASE" : "LOCAL"}');
      print('📡 Creating audio session at: $fullUrl');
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
        return AudioSessionResponse.fromJson(data);
      } else {
        throw Exception('Failed to create session: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error creating audio session: $e');
      throw Exception('Error creating audio session: $e');
    }
  }

  /// Ends an active audio session
  static Future<bool> endSession({
    required String sessionId,
    required int durationSeconds,
  }) async {
    try {
      final requestBody = {
        "session_id": sessionId,
        "duration_seconds": durationSeconds,
      };

      final fullUrl = '$BASE_URL/end_audio_session';
      print('🛑 Ending audio session: $sessionId');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 End Session Status: ${response.statusCode}');

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error ending session: $e');
      return false;
    }
  }

  /// Sends student's audio question and gets AI response
  static Future<AudioQuestionResponse> askQuestion({
    required String sessionId,
    required String audioBase64,
  }) async {
    try {
      final requestBody = {
        "session_id": sessionId,
        "audio_data": audioBase64,
      };

      final fullUrl = '$BASE_URL/process_audio_question';
      print('❓ Sending question for session: $sessionId');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 Question Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return AudioQuestionResponse.fromJson(data);
      } else {
        throw Exception('Failed to process question: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error processing question: $e');
      throw Exception('Error processing question: $e');
    }
  }

  /// NEW: Gets Gloria's welcome audio (without needing student audio)
  static Future<WelcomeAudioResponse> getWelcomeAudio({
    required String sessionId,
    required String welcomeText,
  }) async {
    try {
      final requestBody = {
        "session_id": sessionId,
        "welcome_text": welcomeText,
      };

      final fullUrl = '$BASE_URL/get_welcome_audio';
      print('👋 Getting welcome audio for session: $sessionId');

      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('📊 Welcome Audio Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return WelcomeAudioResponse.fromJson(data);
      } else {
        throw Exception('Failed to get welcome audio: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error getting welcome audio: $e');
      throw Exception('Error getting welcome audio: $e');
    }
  }

  /// Checks session status
  static Future<SessionStatus?> getSessionStatus({
    required String sessionId,
  }) async {
    try {
      final fullUrl = '$BASE_URL/get_audio_session_status';
      
      final response = await http.get(
        Uri.parse('$fullUrl?session_id=$sessionId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return SessionStatus.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error getting status: $e');
      return null;
    }
  }

  /// Mock session creation for testing
  static Future<AudioSessionResponse> createSessionMock({
    required String subject,
    required int chapterNumber,
    required String chapterTitle,
    required String studentName,
    required int grade,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    print('🎭 Mock Audio Session Creation');
    print('Student: $studentName');
    print('Chapter: $chapterTitle ($subject Grade $grade Ch $chapterNumber)');

    return AudioSessionResponse(
      sessionId: 'audio-mock-${DateTime.now().millisecondsSinceEpoch}',
      websocketUrl: 'wss://api.openai.com/v1/realtime',
      ephemeralKey: 'mock-key-${DateTime.now().millisecondsSinceEpoch}',
      status: 'active',
      message: 'Mock audio session created successfully',
    );
  }
}

/// Model class for Audio Session Response
class AudioSessionResponse {
  final String sessionId;
  final String websocketUrl;
  final String ephemeralKey;
  final String status;
  final String? message;

  AudioSessionResponse({
    required this.sessionId,
    required this.websocketUrl,
    required this.ephemeralKey,
    required this.status,
    this.message,
  });

  factory AudioSessionResponse.fromJson(Map<String, dynamic> json) {
    return AudioSessionResponse(
      sessionId: json['session_id'] as String,
      websocketUrl: json['websocket_url'] as String,
      ephemeralKey: json['ephemeral_key'] as String,
      status: json['status'] as String? ?? 'active',
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'websocket_url': websocketUrl,
      'ephemeral_key': ephemeralKey,
      'status': status,
      'message': message,
    };
  }
}

/// Model class for Audio Question Response
class AudioQuestionResponse {
  final String transcript;
  final String responseAudioUrl;
  final String responseText;
  final bool cached;

  AudioQuestionResponse({
    required this.transcript,
    required this.responseAudioUrl,
    required this.responseText,
    this.cached = false,
  });

  factory AudioQuestionResponse.fromJson(Map<String, dynamic> json) {
    return AudioQuestionResponse(
      transcript: json['transcript'] as String,
      responseAudioUrl: json['response_audio_url'] as String,
      responseText: json['response_text'] as String,
      cached: json['cached'] as bool? ?? false,
    );
  }
}

/// NEW: Model class for Welcome Audio Response
class WelcomeAudioResponse {
  final String audioUrl;
  final String text;

  WelcomeAudioResponse({
    required this.audioUrl,
    required this.text,
  });

  factory WelcomeAudioResponse.fromJson(Map<String, dynamic> json) {
    return WelcomeAudioResponse(
      audioUrl: json['audio_url'] as String,
      text: json['text'] as String,
    );
  }
}

/// Model class for Session Status
class SessionStatus {
  final String sessionId;
  final String status;
  final int? durationSeconds;
  final DateTime? startedAt;
  final DateTime? endedAt;

  SessionStatus({
    required this.sessionId,
    required this.status,
    this.durationSeconds,
    this.startedAt,
    this.endedAt,
  });

  factory SessionStatus.fromJson(Map<String, dynamic> json) {
    return SessionStatus(
      sessionId: json['session_id'] as String,
      status: json['status'] as String,
      durationSeconds: json['duration_seconds'] as int?,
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
      'session_id': sessionId,
      'status': status,
      'duration_seconds': durationSeconds,
      'started_at': startedAt?.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
    };
  }
}
