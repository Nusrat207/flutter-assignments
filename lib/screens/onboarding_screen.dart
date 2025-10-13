import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'welcome_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentImageIndex = 0;

  final List<String> _images = [
    'assets/1.png',
    'assets/2.png',
    'assets/3.png',
  ];

  final List<String> _titles = [
    'Welcome to AI Chat',
    'Intelligent Conversations',
    'Ready to Get Started',
  ];

  final List<String> _descriptions = [
    'Experience the power of AI-driven conversations',
    'Get instant, intelligent responses to your questions',
    'Let\'s begin your journey with AI assistance',
  ];

  @override
  void initState() {
    super.initState();
    _startImageRotation();
  }

  void _startImageRotation() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _currentImageIndex = (_currentImageIndex + 1) % _images.length;
        });

        if (_currentImageIndex == 0) {
          Future.delayed(const Duration(seconds: 4), () {
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              );
            }
          });
        } else {
          _startImageRotation();
        }
      }
    });
  }

  void _skipToWelcome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer.withOpacity(0.25),
              theme.colorScheme.secondaryContainer.withOpacity(0.25),
              theme.colorScheme.tertiaryContainer.withOpacity(0.25),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// MAIN COLUMN
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  /// Floating Animated Image
                  SizedBox(
                    height: 320,
                    child: Stack(
                      alignment: Alignment.center,
                      children: List.generate(_images.length, (index) {
                        final isActive = _currentImageIndex == index;

                        return AnimatedOpacity(
                          opacity: isActive ? 1 : 0,
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOut,
                          child: AnimatedScale(
                            scale: isActive ? 1.05 : 0.9,
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeInOut,
                            child: Container(
                              width: 280,
                              height: 280,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(35),
                                boxShadow: [
                                  if (isActive)
                                    BoxShadow(
                                      color: theme.colorScheme.primary.withOpacity(0.4),
                                      blurRadius: 45,
                                      spreadRadius: 8,
                                    ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset(
                                  _images[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            theme.colorScheme.primary,
                                            theme.colorScheme.secondary,
                                          ],
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.image,
                                          size: 80,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  )
                      // Floating & shimmer effect
                      .animate(
                        onPlay: (controller) => controller.repeat(reverse: true),
                      )
                      .moveY(begin: 10, end: -10, duration: 3.seconds, curve: Curves.easeInOut)
                      .then()
                      .shimmer(duration: 2500.ms, color: Colors.white.withOpacity(0.08)),

                  const SizedBox(height: 60),

                  /// Title with smooth fade-slide
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 700),
                    transitionBuilder: (child, animation) {
                      final offsetAnimation = Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: offsetAnimation, child: child),
                      );
                    },
                    child: Text(
                      _titles[_currentImageIndex],
                      key: ValueKey<int>(_currentImageIndex),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                      child: Text(
                        _descriptions[_currentImageIndex],
                        key: ValueKey<int>(_currentImageIndex + 10),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  /// Progress Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_images.length, (index) {
                      final isActive = _currentImageIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: isActive ? 28 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isActive
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primary.withOpacity(0.25),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: theme.colorScheme.primary.withOpacity(0.4),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  )
                                ]
                              : [],
                        ),
                      );
                    }),
                  ),

                  const Spacer(),

                  /// Skip Button with soft entrance
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: TextButton(
                      onPressed: _skipToWelcome,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, color: theme.colorScheme.primary),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 800.ms)
                      .slideY(begin: 0.3, end: 0, duration: 800.ms, curve: Curves.easeOut),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
