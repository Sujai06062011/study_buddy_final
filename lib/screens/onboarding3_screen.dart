// FILE: lib/screens/onboarding3_screen.dart

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../constants/app_colors.dart';
import 'login_screen.dart';

class Onboarding3Screen extends StatefulWidget {
  const Onboarding3Screen({Key? key}) : super(key: key);

  @override
  State<Onboarding3Screen> createState() => _Onboarding3ScreenState();
}

class _Onboarding3ScreenState extends State<Onboarding3Screen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late List<AnimationController> _floatControllers;
  
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  final List<Map<String, dynamic>> aiFeatures = [
    {'icon': Icons.mic, 'color': const Color(0xFF3E68FF), 'label': 'Voice Support'},
    {'icon': Icons.chat_bubble_outline, 'color': const Color(0xFF00C2A8), 'label': 'Ask AI'},
    {'icon': Icons.headphones, 'color': const Color(0xFFFFB800), 'label': 'Listen Mode'},
    {'icon': Icons.psychology, 'color': const Color(0xFFFF6B6B), 'label': 'Smart Tutor'},
    {'icon': Icons.menu_book, 'color': const Color(0xFF9B59B6), 'label': 'Read Aloud'},
    {'icon': Icons.emoji_events, 'color': const Color(0xFFE67E22), 'label': 'Achievements'},
  ];

  @override
  void initState() {
    super.initState();
    
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Create float controllers for each icon
    _floatControllers = List.generate(
      aiFeatures.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 2500),
        vsync: this,
      )..repeat(reverse: true),
    );

    // Stagger the start of each float animation
    for (int i = 0; i < _floatControllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 400), () {
        if (mounted) {
          _floatControllers[i].forward();
        }
      });
    }

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.easeOut,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.easeOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.easeOut,
      ),
    );

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    for (var controller in _floatControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Stack(
            children: [
              // Subtle radial gradient background
              Positioned.fill(
                child: Opacity(
                  opacity: 0.1,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 1.0,
                        colors: [Color(0xFF3E68FF), Colors.transparent],
                        stops: [0.0, 0.7],
                      ),
                    ),
                  ),
                ),
              ),

              // Main Content
              Column(
                children: [
                  // Progress Indicator
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildProgressDot(false),
                        const SizedBox(width: 8),
                        _buildProgressDot(false),
                        const SizedBox(width: 8),
                        _buildProgressDot(true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // AI Robot with Floating Icons
                  SizedBox(
                    width: 280,
                    height: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Floating Feature Icons
                        ...List.generate(aiFeatures.length, (index) {
                          return _buildFloatingIcon(
                            index,
                            aiFeatures[index]['icon'],
                            aiFeatures[index]['color'],
                          );
                        }),

                        // Central Robot
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF667EEA).withOpacity(0.4),
                                    blurRadius: 60,
                                    offset: const Offset(0, 20),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  '🤖',
                                  style: TextStyle(fontSize: 64),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Content
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF222222),
                                  height: 1.35,
                                ),
                                children: [
                                  const TextSpan(text: 'Learn with '),
                                  WidgetSpan(
                                    child: ShaderMask(
                                      shaderCallback: (bounds) => const LinearGradient(
                                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                                      ).createShader(bounds),
                                      child: const Text(
                                        'AI + Voice',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: ' Support'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Ask doubts anytime. Study at your own pace with interactive AI tutor and voice commands.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF666666),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Feature Tags
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: ['Voice Chat', 'Read Aloud', '24/7 AI Tutor']
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                return TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration: Duration(milliseconds: 300 + (entry.key * 100)),
                                  curve: Curves.easeOut,
                                  builder: (context, value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: Opacity(
                                        opacity: value,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF2F6FF),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            entry.value,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF3E68FF),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Get Started Button
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: child,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (context, animation, secondaryAnimation) =>
                                    const LoginScreen(),
                                transitionsBuilder:
                                    (context, animation, secondaryAnimation, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(1, 0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF667EEA).withOpacity(0.4),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '🚀',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Privacy Note
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: child,
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Your learning journey starts here ✨',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingIcon(int index, IconData icon, Color color) {
    // Calculate position in circle
    final angle = (index * 60) - 90; // Distribute in circle
    final radius = 110.0;
    final x = math.cos((angle * math.pi) / 180) * radius;
    final y = math.sin((angle * math.pi) / 180) * radius;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + (index * 80)),
      curve: Curves.elasticOut,
      builder: (context, scaleValue, child) {
        return AnimatedBuilder(
          animation: _floatControllers[index],
          builder: (context, child) {
            final floatValue = _floatControllers[index].value;
            return Transform.translate(
              offset: Offset(
                140 + x, // Center + x offset
                120 + y + (floatValue * 12 - 6), // Center + y offset + float
              ),
              child: Transform.scale(
                scale: scaleValue,
                child: Opacity(
                  opacity: scaleValue.clamp(0.0, 1.0),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProgressDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 32,
      height: 4,
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF3E68FF) : const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
