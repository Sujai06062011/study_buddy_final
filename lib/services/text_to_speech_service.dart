// FILE: lib/services/text_to_speech_service.dart

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TextToSpeechService {
  static final TextToSpeechService _instance = TextToSpeechService._internal();
  factory TextToSpeechService() => _instance;
  TextToSpeechService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  VoidCallback? _onCompleteListener;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isPaused = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Configure TTS
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);  // Normal speed
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Set up completion handler
      _flutterTts.setCompletionHandler(() {
        _isPlaying = false;
        _isPaused = false;
        _onCompleteListener?.call();
      });

      // Error handler
      _flutterTts.setErrorHandler((msg) {
        print('TTS Error: $msg');
        _isPlaying = false;
        _isPaused = false;
      });

      _isInitialized = true;
    } catch (e) {
      print('TTS initialization error: $e');
    }
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) await initialize();
    
    try {
      await stop(); // Stop any current speech
      _isPlaying = true;
      _isPaused = false;
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS speak error: $e');
      _isPlaying = false;
    }
  }

  Future<void> pause() async {
    if (!_isInitialized || !_isPlaying || _isPaused) return;
    
    try {
      await _flutterTts.pause();
      _isPaused = true;
    } catch (e) {
      print('TTS pause error: $e');
    }
  }

  Future<void> resume() async {
    if (!_isInitialized || !_isPaused) return;
    
    try {
      // Note: FlutterTTS doesn't have a direct resume method
      // This is a limitation - you may need to use platform-specific code
      // For now, we'll just set the flag
      _isPaused = false;
    } catch (e) {
      print('TTS resume error: $e');
    }
  }

  Future<void> stop() async {
    if (!_isInitialized) return;
    
    try {
      await _flutterTts.stop();
      _isPlaying = false;
      _isPaused = false;
    } catch (e) {
      print('TTS stop error: $e');
    }
  }

  void setOnCompleteListener(VoidCallback callback) {
    _onCompleteListener = callback;
  }

  void removeOnCompleteListener() {
    _onCompleteListener = null;
  }

  bool get isPlaying => _isPlaying;
  bool get isPaused => _isPaused;

  Future<void> dispose() async {
    await stop();
    _onCompleteListener = null;
  }
}
