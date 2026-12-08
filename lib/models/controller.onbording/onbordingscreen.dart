import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:mgcollection_app/views/authu/login_screen.dart';
import 'package:mgcollection_app/views/user/screens/theme.dart';
import 'package:mgcollection_app/widget/cutom_buttonwidget.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int currentPage = 0;

  bool get isLastPage => currentPage == 2;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'MG COLLECTION',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: finishOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mutedText(context),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: controller,
                  onPageChanged: (index) {
                    setState(() => currentPage = index);
                  },
                  children: [
                    _buildPage(
                      context,
                      badge: 'CURATED STYLE',
                      image:
                          'assets/images/Onboardingimage/splash-screen-image1.png',
                      title: 'Discover Iconic\nEssentials',
                      subtitle:
                          'Explore thoughtfully curated apparel, watches, footwear, and skincare built for everyday elegance.',
                      isDark: isDark,
                    ),
                    _buildPage(
                      context,
                      badge: 'EFFORTLESS SHOPPING',
                      image: 'assets/images/Onboardingimage/10281702.jpg',
                      title: 'Seamless Cart &\nInstant Checkout',
                      subtitle:
                          'Save your favorites, compare top-rated pieces, and pay effortlessly with MG Wallet or UPI.',
                      isDark: isDark,
                    ),
                    _buildPage(
                      context,
                      badge: 'EXPRESS DELIVERY',
                      image:
                          'assets/images/Onboardingimage/Group of customers shopping in online store and huge tablet.jpg',
                      title: 'Fast & Reliable\nDoorstep Delivery',
                      subtitle:
                          'Track every order in real time from our store straight to your doorstep.',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              SmoothPageIndicator(
                controller: controller,
                count: 3,
                effect: ExpandingDotsEffect(
                  dotHeight: 8,
                  dotWidth: 8,
                  expansionFactor: 3.2,
                  spacing: 6,
                  activeDotColor:
                      isDark ? AppColors.accentLight : AppColors.accent,
                  dotColor: AppColors.border(context),
                ),
              ),
              const SizedBox(height: 28),
              CustomButton(
                label: isLastPage ? 'Get Started' : 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: () {
                  if (isLastPage) {
                    finishOnboarding();
                  } else {
                    controller.nextPage(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context, {
    required String badge,
    required String image,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 280,
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.border(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              image,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: isDark ? 0.18 : 0.1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: isDark ? AppColors.accentLight : AppColors.accent,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.mutedText(context),
            ),
          ),
        ),
      ],
    );
  }

  void finishOnboarding() {
    var settingsBox = Hive.box('settings');
    settingsBox.put('onboardingDone', true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }
}
