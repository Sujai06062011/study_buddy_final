// FILE: lib/screens/plus_points_screen.dart

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/auth_service.dart';
import '../services/chapter_content_service.dart';
import '../services/plus_points_api_service.dart';

class PlusPointsScreen extends StatefulWidget {
  final String subject;
  final int chapterNumber;
  final String chapterTitle;

  const PlusPointsScreen({
    Key? key,
    required this.subject,
    required this.chapterNumber,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  State<PlusPointsScreen> createState() => _PlusPointsScreenState();
}

class _PlusPointsScreenState extends State<PlusPointsScreen> {
  int currentStep = 0; // 0: Select topics, 1: Input answer, 2: Results
  bool selectAll = false;
  Set<int> selectedTopics = {};
  String inputMode = 'Type'; // 'Type' or 'Voice'
  bool _isRecording = false;
  bool _isEvaluating = false; // Loading state for API call
  TextEditingController answerController = TextEditingController();
  
  // Real voice recording
  late stt.SpeechToText _speech;
  bool _speechAvailable = false;
  
  // Dynamic loading
  List<Map<String, dynamic>> _dynamicTopics = [];
  bool _isLoading = true;
  bool _hasContent = false;
  int _userGrade = 7;

  // API Response
  PlusPointsEvaluationResponse? _evaluationResponse;
  
  // Expandable topics state
  Map<int, bool> _expandedTopics = {};

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _loadTopics();
  }

  /// Initialize speech recognition
  Future<void> _initializeSpeech() async {
    _speech = stt.SpeechToText();
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        print('Speech error: ${error.errorMsg}');
        if (mounted) {
          setState(() => _isRecording = false);
        }
      },
      onStatus: (status) {
        print('Speech status: $status');
        if (status == 'done' || status == 'notListening') {
          if (mounted) {
            setState(() => _isRecording = false);
          }
        }
      },
    );
    print('Speech available: $_speechAvailable');
  }

  Future<void> _loadTopics() async {
    // Get user's grade
    final grade = AuthService.getCurrentUserGrade() ?? 7;
    setState(() => _userGrade = grade);

    // Load plus points topics
    final topics = await ChapterContentService.getPlusPointsTopics(
      grade: _userGrade,
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
    );

    if (mounted) {
      setState(() {
        if (topics != null && topics.isNotEmpty) {
          _dynamicTopics = topics;
          _hasContent = true;
        } else {
          _dynamicTopics = [];
          _hasContent = false;
        }
        _isLoading = false;
      });
    }
  }

  // Convert dynamic topics to the format expected by existing UI
  List<Map<String, String>> get topics {
    return _dynamicTopics.map((topic) {
      return <String, String>{
        'type': (topic['type'] ?? 'Must-Know') as String,
        'title': '${topic['id']}. ${topic['title']}',
        'id': topic['id'] as String,
      };
    }).toList();
  }

  // Get selected topic IDs for API call
  List<String> get selectedTopicIds {
    return selectedTopics.map((index) {
      if (index < _dynamicTopics.length) {
        return _dynamicTopics[index]['id'] as String;
      }
      return '';
    }).where((id) => id.isNotEmpty).toList();
  }

  // Generate grade string (format: G7)
  String get gradeString {
    return 'G$_userGrade';
  }

  // Generate subject code (format: SCI)
  String get subjectCode {
    return widget.subject.substring(0, 3).toUpperCase();
  }

  // Generate chapter code (format: CH01)
  String get chapterCode {
    return 'CH${widget.chapterNumber.toString().padLeft(2, '0')}';
  }

  /// REAL voice recording with speech-to-text
  Future<void> _toggleRecording() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Speech recognition not available'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (_isRecording) {
      // Stop recording
      await _speech.stop();
      setState(() => _isRecording = false);
    } else {
      // Start recording
      setState(() => _isRecording = true);

      try {
        await _speech.listen(
          onResult: (result) {
            if (mounted) {
              setState(() {
                answerController.text = result.recognizedWords;
              });
            }
          },
          listenFor: const Duration(minutes: 5),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          localeId: 'en_US',
          listenMode: stt.ListenMode.confirmation,
          cancelOnError: true,
        );
      } catch (e) {
        print('Error starting speech: $e');
        if (mounted) {
          setState(() => _isRecording = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not start recording: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  /// Submit answer for evaluation via API
  Future<void> _submitForEvaluation() async {
    if (answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide an answer before submitting'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isEvaluating = true;
    });

    try {
      // Call Real API - All parameters are dynamic based on user selection
      final response = await PlusPointsApiService.evaluateAnswer(
        grade: gradeString,              // Dynamic: e.g., "G7"
        subject: subjectCode,            // Dynamic: e.g., "SCI"
        chapter: chapterCode,            // Dynamic: e.g., "CH01"
        chapterName: widget.chapterTitle, // Dynamic: e.g., "Nutrition in Plants"
        selectedTopics: selectedTopicIds, // Dynamic: e.g., ["1.1", "1.2"]
        userAnswer: answerController.text.trim(),
      );

      // Uncomment below to use MOCK API for testing
      // final response = await PlusPointsApiService.evaluateAnswerMock(
      //   grade: gradeString,
      //   subject: subjectCode,
      //   chapter: chapterCode,
      //   chapterName: widget.chapterTitle,
      //   selectedTopics: selectedTopicIds,
      //   userAnswer: answerController.text.trim(),
      // );

      if (mounted) {
        setState(() {
          _evaluationResponse = response;
          _isEvaluating = false;
          currentStep = 2; // Move to results screen
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isEvaluating = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to evaluate answer: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Chapter', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              Text('Plus Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
            ],
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_hasContent) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Chapter', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              Text('Plus Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
            ],
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 24),
                const Text(
                  'Content not available for this chapter.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1F1F1F)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Plus Points topics will be added soon.',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chapter',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
            Text(
              'Plus Points',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
      body: _isEvaluating
          ? _buildEvaluatingScreen()
          : currentStep == 0
              ? _buildTopicSelection()
              : currentStep == 1
                  ? _buildAnswerInput()
                  : _buildResults(),
    );
  }

  Widget _buildEvaluatingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4E7FFF)),
          ),
          const SizedBox(height: 24),
          const Text(
            'Evaluating your answer...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F1F1F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This may take a few seconds',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicSelection() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with instruction
                const Text(
                  'Select a Sub-Topic',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose topics to demonstrate your knowledge',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 20),

                // Select All / Deselect All at TOP
                InkWell(
                  onTap: () {
                    setState(() {
                      selectAll = !selectAll;
                      if (selectAll) {
                        selectedTopics = Set.from(List.generate(topics.length, (i) => i));
                      } else {
                        selectedTopics.clear();
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: selectAll ? const Color(0xFFEFF6FF) : const Color(0xFFF9FAFB),
                      border: Border.all(
                        color: selectAll ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                        width: selectAll ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: selectAll ? const Color(0xFF4E7FFF) : Colors.white,
                            border: Border.all(
                              color: selectAll ? const Color(0xFF4E7FFF) : const Color(0xFFD1D5DB),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: selectAll
                              ? const Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            selectAll ? 'Deselect All' : 'Select All',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: selectAll ? const Color(0xFF4E7FFF) : const Color(0xFF374151),
                            ),
                          ),
                        ),
                        Text(
                          '${selectedTopics.length}/${topics.length}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: selectAll ? const Color(0xFF4E7FFF) : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Topic List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: topics.length,
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    final isSelected = selectedTopics.contains(index);
                    final topicType = topic['type'] ?? 'Must-Know';
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedTopics.remove(index);
                            } else {
                              selectedTopics.add(index);
                            }
                            selectAll = selectedTopics.length == topics.length;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF4E7FFF) : Colors.white,
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFD1D5DB),
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      topicType,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: topicType == 'Must-Know' 
                                            ? const Color(0xFF4E7FFF)
                                            : const Color(0xFF10B981),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      topic['title']!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected ? const Color(0xFF1F1F1F) : const Color(0xFF374151),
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
              ],
            ),
          ),
        ),

        // Continue Button
        Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedTopics.isEmpty
                  ? null
                  : () {
                      setState(() {
                        currentStep = 1;
                      });
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E7FFF),
                disabledBackgroundColor: const Color(0xFFE5E7EB),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                selectedTopics.isEmpty 
                    ? 'Start Practice'
                    : 'Start Practice (${selectedTopics.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selectedTopics.isEmpty ? const Color(0xFF9CA3AF) : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerInput() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selected Topics Display
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selected Topics',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E7FFF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...selectedTopics.map((index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Color(0xFF1F1F1F))),
                              Expanded(
                                child: Text(
                                  topics[index]['title']!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF1F1F1F),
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

                const SizedBox(height: 24),

                // Choose how to answer
                const Text(
                  'Choose how to answer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 16),

                // Type/Voice Toggle
                Row(
                  children: [
                    Expanded(
                      child: _buildInputModeButton('Type', Icons.edit),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputModeButton('Voice', Icons.mic),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Answer Input
                const Text(
                  'Explain what you know about this topic',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 12),

                if (inputMode == 'Type')
                  TextField(
                    controller: answerController,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: 'Type your answer here...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF4E7FFF), width: 2),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  )
                else
                  Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _toggleRecording,
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: _isRecording ? Colors.red : const Color(0xFF4E7FFF),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _isRecording ? Icons.stop : Icons.mic,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isRecording ? 'Recording...' : 'Tap to start recording',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (answerController.text.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Transcribed Text:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: answerController,
                          maxLines: 8,
                          decoration: InputDecoration(
                            hintText: 'Edit your transcribed text here...',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF4E7FFF), width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),

        // Submit Button
        Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitForEvaluation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4E7FFF),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Submit for Evaluation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputModeButton(String mode, IconData icon) {
    final isSelected = inputMode == mode;
    return InkWell(
      onTap: () {
        setState(() {
          inputMode = mode;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFF9CA3AF),
            ),
            const SizedBox(height: 8),
            Text(
              mode,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSelected ? const Color(0xFF4E7FFF) : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_evaluationResponse == null) {
      return const Center(
        child: Text('No evaluation data available'),
      );
    }

    final response = _evaluationResponse!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score Card - Enhanced Design
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF4E7FFF), width: 2),
                  ),
                  child: Row(
                    children: [
                      // Score Circle
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF4E7FFF), width: 3),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${response.overallScore}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4E7FFF),
                                ),
                              ),
                              const Text(
                                '/100',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Score Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ...List.generate(4, (index) {
                                  final filled = response.overallScore >= ((index + 1) * 25);
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.star,
                                      size: 20,
                                      color: filled ? const Color(0xFFFBBF24) : const Color(0xFFE5E7EB),
                                    ),
                                  );
                                }),
                                const SizedBox(width: 4),
                                Text(
                                  '${(response.overallScore / 25).floor()}/4',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              response.grade,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              response.summaryFeedback,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Topic Breakdown Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Topic Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    Text(
                      '(${response.topics.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Enhanced Expandable Topic Cards
                ...response.topics.asMap().entries.map((entry) {
                  final index = entry.key;
                  final topic = entry.value;
                  return _buildEnhancedTopicCard(topic, index);
                }),
              ],
            ),
          ),
        ),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      currentStep = 0;
                      selectedTopics.clear();
                      selectAll = false;
                      answerController.clear();
                      inputMode = 'Type';
                      _evaluationResponse = null;
                      _expandedTopics.clear();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E7FFF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.refresh, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Try Another Topic',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Back to Chapter',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4E7FFF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedTopicCard(TopicEvaluation topic, int index) {
    final isExpanded = _expandedTopics[index] ?? false;
    final scoreColor = _getScoreColor(topic.score);
    final hasFeedback = topic.missing.toLowerCase() != 'none' || 
                       topic.incomplete.toLowerCase() != 'none' || 
                       topic.incorrect.toLowerCase() != 'none';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isExpanded ? const Color(0xFF4E7FFF) : const Color(0xFFE5E7EB),
            width: isExpanded ? 2 : 1,
          ),
          boxShadow: isExpanded ? [
            BoxShadow(
              color: const Color(0xFF4E7FFF).withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Column(
          children: [
            // Header - Always Visible
            InkWell(
              onTap: () {
                setState(() {
                  _expandedTopics[index] = !isExpanded;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Topic Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.topic,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            topic.feedback.isNotEmpty && topic.feedback != 'None'
                                ? topic.feedback
                                : 'Good understanding of this topic',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: isExpanded ? null : 1,
                            overflow: isExpanded ? null : TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Score Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: scoreColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${topic.score}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: scoreColor,
                            ),
                          ),
                          Text(
                            '/100',
                            style: TextStyle(
                              fontSize: 11,
                              color: scoreColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Expand Icon
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: const Color(0xFF6B7280),
                    ),
                  ],
                ),
              ),
            ),

            // Expanded Content
            if (isExpanded && hasFeedback) ...[
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Missing Concepts
                    if (topic.missing.isNotEmpty && topic.missing.toLowerCase() != 'none') ...[
                      _buildFeedbackSection(
                        'Missing Concepts',
                        topic.missing,
                        Icons.info_outline,
                        const Color(0xFFFEF3C7),
                        const Color(0xFFF59E0B),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Incomplete Explanation
                    if (topic.incomplete.isNotEmpty && topic.incomplete.toLowerCase() != 'none') ...[
                      _buildFeedbackSection(
                        'Incomplete Explanation',
                        topic.incomplete,
                        Icons.pending_outlined,
                        const Color(0xFFDEDEFE),
                        const Color(0xFF4E7FFF),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Incorrect Information
                    if (topic.incorrect.isNotEmpty && topic.incorrect.toLowerCase() != 'none') ...[
                      _buildFeedbackSection(
                        'Incorrect Information',
                        topic.incorrect,
                        Icons.error_outline,
                        const Color(0xFFFEE2E2),
                        const Color(0xFFEF4444),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackSection(String title, String content, IconData icon, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF374151),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }


  Color _getScoreColor(int score) {
    if (score >= 80) return const Color(0xFF10B981); // Green
    if (score >= 60) return const Color(0xFFFBBF24); // Yellow
    return const Color(0xFFEF4444); // Red
  }

  @override
  void dispose() {
    answerController.dispose();
    _speech.cancel();
    super.dispose();
  }
}