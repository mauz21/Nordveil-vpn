import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/router/app_router.dart';

/// Three-page onboarding flow shown on first launch.
class OnboardingScreen extends StatefulWidget {
  /// Creates the onboarding screen.
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _OnboardingPageData(
      headline: 'Military-Grade Encryption',
      body:
          'Your traffic is wrapped in hardened encryption before it leaves your device.',
      animationAsset: 'assets/animations/shield.json',
      colors: [Color(0xFF0A0E1A), Color(0xFF151A3A)],
    ),
    _OnboardingPageData(
      headline: '60+ Countries, 1-Tap Connect',
      body:
          'Find the fastest route automatically or choose any NordVeil location yourself.',
      animationAsset: 'assets/animations/globe.json',
      colors: [Color(0xFF08131F), Color(0xFF0B3A4A)],
    ),
    _OnboardingPageData(
      headline: 'Zero Logs, Always Private',
      body:
          'NordVeil does not track browsing activity, DNS requests, or session history.',
      animationAsset: 'assets/animations/privacy.json',
      colors: [Color(0xFF100B1E), Color(0xFF251640)],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = _pages[_pageIndex];
    final isLastPage = _pageIndex == _pages.length - 1;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: currentPage.colors,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  return _OnboardingPage(data: _pages[index]);
                },
              ),
              Positioned(
                top: 10,
                right: 16,
                child: AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: isLastPage
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: TextButton(
                    onPressed: _finish,
                    child: Text(
                      'Skip',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  secondChild: const SizedBox(width: 64, height: 48),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 26,
                child: Column(
                  children: [
                    _DotsIndicator(
                      count: _pages.length,
                      activeIndex: _pageIndex,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryLight,
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusLg),
                          boxShadow: AppDimensions.primaryGlow,
                        ),
                        child: ElevatedButton(
                          onPressed: isLastPage ? _finish : _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.transparent,
                            shadowColor: AppColors.transparent,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: Text(
                              isLastPage ? 'Get Started' : 'Next',
                              key: ValueKey(isLastPage),
                            ),
                          ),
                        ),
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
  }

  Future<void> _nextPage() {
    return _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    AppRouter.markOnboardingSeen();
    context.go(AppRoutes.home);
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 132),
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: Center(
              child: Lottie.asset(
                data.animationAsset,
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 360),
            crossFadeState: CrossFadeState.showFirst,
            firstChild: _OnboardingCopy(data: data),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _OnboardingCopy extends StatelessWidget {
  const _OnboardingCopy({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          data.headline,
          textAlign: TextAlign.center,
          style: AppTextStyles.displayLarge,
        ),
        const SizedBox(height: 14),
        Text(
          data.body,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final active = activeIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: active ? 26 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.primaryLight : AppColors.textMuted,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
        );
      }),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.headline,
    required this.body,
    required this.animationAsset,
    required this.colors,
  });

  final String headline;
  final String body;
  final String animationAsset;
  final List<Color> colors;
}
