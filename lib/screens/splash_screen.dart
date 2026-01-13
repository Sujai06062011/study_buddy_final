// FILE: lib/screens/splash_screen.dart
// Animated splash screen matching the new design

import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'onboarding1_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _orbitController;
  late AnimationController _symbolController;
  
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Math symbols
  final List<String> mathSymbols = ['π', '∑', '∫', '√', '∞', 'α', 'β', 'θ'];
  
  // Chemistry elements
  final List<String> chemElements = ['H₂O', 'CO₂', 'O₂', 'NaCl'];

  @override
  void initState() {
    super.initState();
    
    // Main animation controller
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Orbit animation controller
    _orbitController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    // Symbol animation controller
    _symbolController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );

    _mainController.forward();

    // Navigate after 3.5 seconds
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const Onboarding1Screen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _orbitController.dispose();
    _symbolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
        ),
        child: Stack(
          children: [
            // Animated background orbs
            _buildBackgroundOrbs(),
            
            // Floating math symbols
            ..._buildFloatingSymbols(),
            
            // Floating chemistry elements
            ..._buildFloatingChemistry(),
            
            // Orbiting science icons (simplified - just decorative circles)
            _buildOrbitingIcons(),
            
            // Main content
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LearnLI Text with gradient
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Learn',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 4),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                            TextSpan(
                              text: 'LI',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF00F5D4),
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 4),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // AI-POWERED LEARNING subtitle
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.rocket_launch,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'AI-POWERED LEARNING',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Loading dots
                      _buildLoadingDots(),
                    ],
                  ),
                ),
              ),
            ),
            
            // Bottom badge
            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      'Empowering Students - AI-powered Learning Intelligence, anywhere 🚀',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundOrbs() {
    return Stack(
      children: [
        // Teal orb
        AnimatedBuilder(
          animation: _orbitController,
          builder: (context, child) {
            return Positioned(
              top: 80 + math.sin(_orbitController.value * 2 * math.pi) * 20,
              left: 40 + math.cos(_orbitController.value * 2 * math.pi) * 30,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00F5D4), Color(0xFF00C2A8)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F5D4).withOpacity(0.3),
                      blurRadius: 60,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        
        // Pink orb
        AnimatedBuilder(
          animation: _orbitController,
          builder: (context, child) {
            return Positioned(
              bottom: 128 - math.sin(_orbitController.value * 2 * math.pi) * 25,
              right: 32 - math.cos(_orbitController.value * 2 * math.pi) * 25,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB8D1), Color(0xFFFF6B9D)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB8D1).withOpacity(0.25),
                      blurRadius: 60,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _buildFloatingSymbols() {
    return List.generate(mathSymbols.length, (index) {
      return AnimatedBuilder(
        animation: _symbolController,
        builder: (context, child) {
          final progress = (_symbolController.value + (index * 0.125)) % 1.0;
          return Positioned(
            left: MediaQuery.of(context).size.width * (0.15 + (index * 0.1)),
            top: MediaQuery.of(context).size.height * (0.2 + (index % 3) * 0.2) -
                (progress * 60),
            child: Opacity(
              opacity: (1 - progress) * 0.3,
              child: Transform.rotate(
                angle: progress * 2 * math.pi,
                child: Text(
                  mathSymbols[index],
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  List<Widget> _buildFloatingChemistry() {
    return List.generate(chemElements.length, (index) {
      return AnimatedBuilder(
        animation: _symbolController,
        builder: (context, child) {
          final progress = (_symbolController.value + (index * 0.15)) % 1.0;
          return Positioned(
            right: MediaQuery.of(context).size.width * (0.1 + (index * 0.15)),
            bottom: MediaQuery.of(context).size.height * (0.3 + (index % 2) * 0.15) -
                (progress * 40),
            child: Opacity(
              opacity: (1 - progress) * 0.25,
              child: Transform.scale(
                scale: 0.8 + (math.sin(progress * math.pi) * 0.4),
                child: Text(
                  chemElements[index],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildOrbitingIcons() {
    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: AnimatedBuilder(
          animation: _orbitController,
          builder: (context, child) {
            return Stack(
              children: [
                // Icon 1
                Transform.translate(
                  offset: Offset(
                    math.cos(_orbitController.value * 2 * math.pi) * 140,
                    math.sin(_orbitController.value * 2 * math.pi) * 140,
                  ),
                  child: const Icon(
                    Icons.science,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                
                // Icon 2
                Transform.translate(
                  offset: Offset(
                    math.cos((_orbitController.value + 0.33) * 2 * math.pi) * 120,
                    math.sin((_orbitController.value + 0.33) * 2 * math.pi) * 120,
                  ),
                  child: const Icon(
                    Icons.calculate,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                
                // Icon 3
                Transform.translate(
                  offset: Offset(
                    math.cos((_orbitController.value + 0.66) * 2 * math.pi) * 130,
                    math.sin((_orbitController.value + 0.66) * 2 * math.pi) * 130,
                  ),
                  child: const Icon(
                    Icons.lightbulb,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _symbolController,
          builder: (context, child) {
            final progress = (_symbolController.value * 3 + index) % 3;
            final opacity = progress < 1 ? 1.0 : 0.5;
            final offset = progress < 1 ? -10.0 : 0.0;
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              transform: Matrix4.translationValues(0, offset, 0),
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(opacity),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
