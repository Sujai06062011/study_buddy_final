// lib/screens/elevenlabs_learning_screen_sdk.dart
// OFFICIAL ELEVENLABS SDK IMPLEMENTATION
// Uses elevenlabs_agents package - handles everything automatically!

import 'package:flutter/material.dart';
import 'package:elevenlabs_agents/elevenlabs_agents.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/elevenlabs_audio_service.dart';
import 'dart:async';

class ElevenLabsLearningScreen extends StatefulWidget {
  final String conversationId;
  final String conversationToken;  // Changed from signedUrl
  final String chapterTitle;
  final String subject;
  final int chapterNumber;
  final String studentName;

  const ElevenLabsLearningScreen({
    Key? key,
    required this.conversationId,
    required this.conversationToken,  // Changed from signedUrl
    required this.chapterTitle,
    required this.subject,
    required this.chapterNumber,
    required this.studentName,
  }) : super(key: key);

  @override
  State<ElevenLabsLearningScreen> createState() => _ElevenLabsLearningScreenState();
}

class _ElevenLabsLearningScreenState extends State<ElevenLabsLearningScreen> {
  late ConversationClient _client;
  
  bool _isConnected = false;
  bool _gloriaIsSpeaking = false;
  int _sessionDuration = 0;
  Timer? _durationTimer;
  DateTime? _sessionStartTime;
  String _statusMessage = 'Connecting...';
  String _conversationId = '';
  
  final List<String> _messages = [];
  
  @override
  void initState() {
    super.initState();
    _sessionStartTime = DateTime.now();
    _initializeClient();
    _startSessionTimer();
  }

  Future<void> _initializeClient() async {
    // Request microphone permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      setState(() => _statusMessage = 'Microphone permission required');
      return;
    }

    // Initialize the ElevenLabs client with callbacks
    _client = ConversationClient(
      callbacks: ConversationCallbacks(
        // Connection events
        onConnect: ({required conversationId}) {
          print('✅ Connected: $conversationId');
          setState(() {
            _isConnected = true;
            _conversationId = conversationId;
            _statusMessage = 'Connected! Start speaking...';
          });
        },
        
        onDisconnect: (details) {
          print('🔚 Disconnected: ${details.reason}');
          setState(() {
            _isConnected = false;
            _statusMessage = 'Disconnected';
          });
        },
        
        onError: (message, [context]) {
          print('❌ Error: $message');
          setState(() {
            _statusMessage = 'Error: $message';
          });
        },
        
        // Mode changes (speaking/listening)
        onModeChange: ({required mode}) {
          print('🔄 Mode: ${mode.name}');
          setState(() {
            _gloriaIsSpeaking = mode == ConversationMode.speaking;
            _statusMessage = mode == ConversationMode.speaking 
                ? 'Li is speaking...' 
                : 'Listening...';
          });
        },
        
        // User transcript events
        onUserTranscript: ({required transcript, required eventId}) {
          print('🎤 You said: $transcript');
          setState(() {
            _messages.add('You: $transcript');
          });
        },
        
        // Messages from both user and agent
        onMessage: ({required message, required source}) {
          print('💬 [${source.name}]: $message');
          setState(() {
            final sourceName = source.name == 'agent' ? 'Li' : 'You';
            _messages.add('$sourceName: $message');
          });
        },
      ),
    );

    // Start the session using conversation token
    await _startSession();
  }

  Future<void> _startSession() async {
    try {
      print('📤 Starting session with WebRTC...');
      
      // Start session using conversation token (WebRTC)
      // The SDK handles all audio automatically!
      await _client.startSession(
        conversationToken: widget.conversationToken,  // Use WebRTC token
        userId: widget.studentName,
      );
      
      print('✅ Session started!');
      
    } catch (e) {
      print('❌ Session error: $e');
      setState(() {
        _statusMessage = 'Failed to start: $e';
      });
    }
  }

  void _startSessionTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _sessionStartTime != null) {
        setState(() {
          _sessionDuration = DateTime.now().difference(_sessionStartTime!).inSeconds;
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _endSession() async {
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Lesson?'),
        content: Text('Duration: ${_formatDuration(_sessionDuration)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continue'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('End'),
          ),
        ],
      ),
    );

    if (shouldEnd == true) {
      await _client.endSession();
      
      await ElevenLabsAudioService.endSession(
        conversationId: widget.conversationId,
        durationSeconds: _sessionDuration,
      );
      
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _client.endSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _endSession();
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: _endSession,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Learn with Li (Audio)',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.chapterTitle,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF10B981)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer, color: Color(0xFF10B981), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(_sessionDuration),
                    style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Avatar and Status
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Gloria Avatar
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: _gloriaIsSpeaking
                              ? [const Color(0xFF10B981), const Color(0xFF059669)]
                              : _isConnected
                                  ? [const Color(0xFF8B5CF6), const Color(0xFFEC4899)]
                                  : [const Color(0xFF6B7280), const Color(0xFF4B5563)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (_gloriaIsSpeaking
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF8B5CF6))
                                .withOpacity(0.4),
                            blurRadius: _gloriaIsSpeaking ? 40 : 20,
                            spreadRadius: _gloriaIsSpeaking ? 15 : 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        _gloriaIsSpeaking ? Icons.record_voice_over : Icons.person,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Status Message
                    Text(
                      _statusMessage,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 60),
                    
                    // Info Card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _gloriaIsSpeaking ? Icons.volume_up : Icons.mic,
                            color: _gloriaIsSpeaking
                                ? const Color(0xFF10B981)
                                : const Color(0xFF8B5CF6),
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _gloriaIsSpeaking
                                ? 'Listen to Li...'
                                : 'Speak naturally!',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isConnected
                                ? 'Li can hear you. Ask questions anytime!'
                                : 'Connecting...',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // End Button
                    ElevatedButton(
                      onPressed: _endSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'End Lesson',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Conversation History (optional - show last 3 messages)
            // if (_messages.isNotEmpty)
            //   Container(
            //     constraints: const BoxConstraints(maxHeight: 120), // Limit height
            //     padding: const EdgeInsets.all(16),
            //     decoration: const BoxDecoration(
            //       color: Colors.white,
            //       border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            //     ),
            //     child: SingleChildScrollView( // Make scrollable
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           const Text(
            //             'Recent conversation:',
            //             style: TextStyle(
            //               fontWeight: FontWeight.w600,
            //               color: Color(0xFF6B7280),
            //             ),
            //           ),
            //           const SizedBox(height: 8),
            //           ..._messages.reversed.take(3).map( // Show last 3, newest first
            //                 (msg) => Padding(
            //                   padding: const EdgeInsets.only(bottom: 4),
            //                   child: Text(
            //                     msg,
            //                     style: const TextStyle(fontSize: 12),
            //                     maxLines: 2,
            //                     overflow: TextOverflow.ellipsis,
            //                   ),
            //                 ),
            //               ),
            //         ],
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}
