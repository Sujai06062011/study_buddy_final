import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:async';
import 'dart:math' as math;

/// Enhanced version with complete plant visualization and particle effects
class PhotosynthesisLearningAdvanced extends StatefulWidget {
  const PhotosynthesisLearningAdvanced({Key? key}) : super(key: key);

  @override
  State<PhotosynthesisLearningAdvanced> createState() =>
      _PhotosynthesisLearningAdvancedState();
}

class _PhotosynthesisLearningAdvancedState
    extends State<PhotosynthesisLearningAdvanced> with TickerProviderStateMixin {
  int currentStep = 0;
  bool isPlaying = false;
  bool isSpeaking = false;
  FlutterTts flutterTts = FlutterTts();
  Timer? autoPlayTimer;

  // Main animation controllers
  late AnimationController mainController;
  late AnimationController particleController;
  late AnimationController pulseController;

  // Individual step animations
  late Animation<double> sunRiseAnimation;
  late Animation<double> co2FlowAnimation;
  late Animation<double> waterFlowAnimation;
  late Animation<double> leafGlowAnimation;
  late Animation<double> glucoseFormAnimation;
  late Animation<double> oxygenReleaseAnimation;

  final List<Map<String, dynamic>> steps = [
    {
      'title': 'Sunlight absorbed',
      'description': 'The leaf absorbs sunlight energy through chlorophyll',
      'emoji': '☀️',
      'color': Color(0xFFFFB300),
      'icon': Icons.wb_sunny,
    },
    {
      'title': 'Carbon dioxide enters',
      'description': 'CO₂ enters through tiny pores called stomata',
      'emoji': '💨',
      'color': Color(0xFF90A4AE),
      'icon': Icons.air,
    },
    {
      'title': 'Water travels up',
      'description': 'Water from roots travels to leaves through xylem',
      'emoji': '💧',
      'color': Color(0xFF2196F3),
      'icon': Icons.water_drop,
    },
    {
      'title': 'Photosynthesis begins',
      'description': 'Chlorophyll uses sunlight to combine CO₂ and water',
      'emoji': '🌿',
      'color': Color(0xFF4CAF50),
      'icon': Icons.eco,
    },
    {
      'title': 'Glucose produced',
      'description': 'The plant creates glucose (food) for energy',
      'emoji': '🍬',
      'color': Color(0xFFFF6F00),
      'icon': Icons.cookie,
    },
    {
      'title': 'Oxygen released',
      'description': 'Oxygen is released as a byproduct into the air',
      'emoji': '💨',
      'color': Color(0xFF03A9F4),
      'icon': Icons.bubble_chart,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeTts();
  }

  void _initializeAnimations() {
    // Main controller for overall timing
    mainController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    // Particle animation controller (continuous loop)
    particleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    // Pulse animation for active elements
    pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    // Individual animations for each step
    sunRiseAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.easeOut,
    );

    co2FlowAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.easeInOut,
    );

    waterFlowAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.easeInOut,
    );

    leafGlowAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.elasticOut,
    );

    glucoseFormAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.bounceOut,
    );

    oxygenReleaseAnimation = CurvedAnimation(
      parent: mainController,
      curve: Curves.easeOut,
    );
  }

  void _initializeTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.1);

    flutterTts.setStartHandler(() {
      setState(() {
        isSpeaking = true;
      });
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        isSpeaking = false;
      });
    });
  }

  void _playStepAnimation() {
    mainController.reset();
    mainController.forward();
  }

  void _speak(String text) async {
    await flutterTts.stop();
    await flutterTts.speak(text);
  }

  void _stopSpeaking() async {
    await flutterTts.stop();
  }

  void _playSequence() {
    if (isPlaying) {
      _pauseSequence();
      return;
    }

    setState(() {
      isPlaying = true;
    });
    _playCurrentStep();
  }

  void _playCurrentStep() {
    if (!isPlaying) return;

    _playStepAnimation();
    _speak('${steps[currentStep]['title']}. ${steps[currentStep]['description']}');

    autoPlayTimer = Timer(const Duration(seconds: 6), () {
      if (currentStep < steps.length - 1) {
        setState(() {
          currentStep++;
        });
        _playCurrentStep();
      } else {
        _pauseSequence();
      }
    });
  }

  void _pauseSequence() {
    setState(() {
      isPlaying = false;
    });
    autoPlayTimer?.cancel();
    _stopSpeaking();
  }

  void _resetSequence() {
    _pauseSequence();
    setState(() {
      currentStep = 0;
    });
    _playStepAnimation();
  }

  @override
  void dispose() {
    mainController.dispose();
    particleController.dispose();
    pulseController.dispose();
    flutterTts.stop();
    autoPlayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressIndicator(),
            Expanded(
              flex: 3,
              child: _buildAnimationArea(),
            ),
            _buildStepInfo(),
            _buildTapToLearnButtons(),
            _buildControlButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Photosynthesis',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'How Plants Make Food',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              // Pause any playing animations and speech
              _pauseSequence();
              // Navigate back
              Navigator.of(context).pop();
            },
            iconSize: 28,
            color: const Color(0xFF666666),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Step: ${currentStep + 1} of ${steps.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: steps[currentStep]['color'],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  steps[currentStep]['title']!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / steps.length,
              backgroundColor: const Color(0xFFE0E0E0),
              valueColor: AlwaysStoppedAnimation<Color>(
                steps[currentStep]['color'],
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimationArea() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background
            _buildBackground(),
            
            // Plant structure (always visible)
            _buildPlantStructure(),
            
            // Animated elements based on step
            _buildStepAnimation(),
            
            // Particle effects
            _buildParticleEffects(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFE3F2FD),
            const Color(0xFFFFFDE7).withOpacity(0.5),
            const Color(0xFFA5D6A7).withOpacity(0.3),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantStructure() {
    return CustomPaint(
      size: Size.infinite,
      painter: PlantPainter(currentStep: currentStep),
    );
  }

  Widget _buildStepAnimation() {
    return Stack(
      children: [
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: _getStepWidget(),
          ),
        ),
      ],
    );
  }

  Widget _getStepWidget() {
    switch (currentStep) {
      case 0:
        return _buildSunAnimation();
      case 1:
        return _buildCO2Animation();
      case 2:
        return _buildWaterAnimation();
      case 3:
        return _buildChlorophyllAnimation();
      case 4:
        return _buildGlucoseAnimation();
      case 5:
        return _buildOxygenAnimation();
      default:
        return const SizedBox.shrink(key: ValueKey(-1));
    }
  }

  Widget _buildSunAnimation() {
    return Align(
      key: const ValueKey(0),
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(sunRiseAnimation),
          child: FadeTransition(
            opacity: sunRiseAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: Tween<double>(begin: 1.0, end: 1.15).animate(pulseController),
                  child: Icon(
                    Icons.wb_sunny,
                    size: 100,
                    color: steps[0]['color'],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Text(
                    'Light Energy',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF666666),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCO2Animation() {
    return SlideTransition(
      key: const ValueKey(1),
      position: Tween<Offset>(
        begin: const Offset(-1.5, 0),
        end: const Offset(-0.2, -0.1),
      ).animate(co2FlowAnimation),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.air, size: 60, color: Color(0xFF90A4AE)),
          Text(
            'CO₂',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterAnimation() {
    return Align(
      key: const ValueKey(2),
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1.5),
            end: const Offset(0, 0),
          ).animate(waterFlowAnimation),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.water_drop, size: 60, color: Color(0xFF2196F3)),
              Text(
                'H₂O',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2196F3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChlorophyllAnimation() {
    return ScaleTransition(
      key: const ValueKey(3),
      scale: leafGlowAnimation,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.eco,
            size: 100,
            color: steps[3]['color'],
          ),
          const SizedBox(height: 10),
          const Text(
            'Chlorophyll Active!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4CAF50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlucoseAnimation() {
    return ScaleTransition(
      key: const ValueKey(4),
      scale: glucoseFormAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: steps[4]['color'].withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cookie,
              size: 70,
              color: steps[4]['color'],
            ),
            const SizedBox(height: 10),
            const Text(
              'C₆H₁₂O₆',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6F00),
              ),
            ),
            const Text(
              'Glucose',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF666666),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOxygenAnimation() {
    return SlideTransition(
      key: const ValueKey(5),
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(0, -1.5),
      ).animate(oxygenReleaseAnimation),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1.0, end: 0.0).animate(oxygenReleaseAnimation),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bubble_chart,
              size: 80,
              color: steps[5]['color'],
            ),
            const Text(
              'O₂',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF03A9F4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticleEffects() {
    if (currentStep != 0) return const SizedBox();

    return CustomPaint(
      size: Size.infinite,
      painter: ParticlePainter(animation: particleController),
    );
  }

  Widget _buildStepInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: steps[currentStep]['color'].withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: steps[currentStep]['color'].withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: steps[currentStep]['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              steps[currentStep]['icon'],
              size: 32,
              color: steps[currentStep]['color'],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  steps[currentStep]['title']!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps[currentStep]['description']!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTapToLearnButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tap to Learn More',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildInfoButton(
                  'Sunlight ☀️',
                  const Color(0xFFFFB300),
                  () => _showInfoDialog(
                    'Sunlight Energy',
                    'Plants capture light energy from the sun using chlorophyll pigments in their leaves. This energy is essential to power the chemical reactions of photosynthesis.',
                    Icons.wb_sunny,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoButton(
                  'Chlorophyll 🌿',
                  const Color(0xFF4CAF50),
                  () => _showInfoDialog(
                    'Chlorophyll',
                    'Chlorophyll is the green pigment in leaves that absorbs sunlight. It\'s located in chloroplasts and is what makes leaves appear green!',
                    Icons.eco,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoButton(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color.withOpacity(0.8),
            ),
          ),
        ),
      ),
    );
  }

  void _showInfoDialog(String title, String content, IconData icon) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(icon, color: const Color(0xFF4CAF50)),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Text(
          content,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: isPlaying ? Icons.pause_circle : Icons.play_circle,
            label: isPlaying ? 'Pause' : 'Play',
            color: const Color(0xFF4A90E2),
            onPressed: _playSequence,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for plant structure
class PlantPainter extends CustomPainter {
  final int currentStep;

  PlantPainter({required this.currentStep});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw stem
    paint.color = const Color(0xFF8BC34A);
    final stemPath = Path();
    stemPath.moveTo(size.width / 2, size.height * 0.8);
    stemPath.lineTo(size.width / 2, size.height * 0.4);
    canvas.drawPath(stemPath, paint);

    // Draw leaves
    paint.style = PaintingStyle.fill;
    paint.color = currentStep >= 3
        ? const Color(0xFF4CAF50)
        : const Color(0xFF8BC34A);

    // Left leaf
    final leftLeaf = Path();
    leftLeaf.moveTo(size.width / 2, size.height * 0.5);
    leftLeaf.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.45,
      size.width * 0.25,
      size.height * 0.5,
    );
    leftLeaf.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.55,
      size.width / 2,
      size.height * 0.52,
    );
    canvas.drawPath(leftLeaf, paint);

    // Right leaf
    final rightLeaf = Path();
    rightLeaf.moveTo(size.width / 2, size.height * 0.5);
    rightLeaf.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.45,
      size.width * 0.75,
      size.height * 0.5,
    );
    rightLeaf.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.55,
      size.width / 2,
      size.height * 0.52,
    );
    canvas.drawPath(rightLeaf, paint);

    // Draw roots
    if (currentStep >= 2) {
      paint.color = const Color(0xFF795548);
      paint.strokeWidth = 2;
      paint.style = PaintingStyle.stroke;

      final rootPath = Path();
      rootPath.moveTo(size.width / 2, size.height * 0.8);
      rootPath.quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.9,
        size.width * 0.35,
        size.height * 0.95,
      );
      canvas.drawPath(rootPath, paint);

      final rootPath2 = Path();
      rootPath2.moveTo(size.width / 2, size.height * 0.8);
      rootPath2.quadraticBezierTo(
        size.width * 0.6,
        size.height * 0.9,
        size.width * 0.65,
        size.height * 0.95,
      );
      canvas.drawPath(rootPath2, paint);
    }
  }

  @override
  bool shouldRepaint(PlantPainter oldDelegate) =>
      currentStep != oldDelegate.currentStep;
}

// Custom painter for particle effects
class ParticlePainter extends CustomPainter {
  final Animation<double> animation;

  ParticlePainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFB300).withOpacity(0.6);

    for (int i = 0; i < 5; i++) {
      final progress = (animation.value + (i * 0.2)) % 1.0;
      final x = size.width * 0.2 + (i * size.width * 0.15);
      final y = size.height * 0.1 + (progress * size.height * 0.3);
      final radius = 4 * (1 - progress);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}
