import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo_tile.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.placeholderLabel,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String placeholderLabel;
  final String title;
  final String subtitle;
}

/// First-launch 2-screen onboarding using clean placeholder graphics until F5.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.medical_services_outlined,
      placeholderLabel: 'Pharmacy catalog',
      title: 'Medicines and health products, delivered',
      subtitle:
          'Browse the full IbnSina Pharma catalog and order from your phone.',
    ),
    _OnboardingSlide(
      icon: Icons.local_shipping_outlined,
      placeholderLabel: 'Delivery and tracking',
      title: 'Order in a few taps',
      subtitle:
          'Pay on delivery or by card, then follow your order from the Orders tab.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await context.read<AuthProvider>().completeOnboarding();
  }

  Future<void> _onPrimaryPressed() async {
    if (_currentPage < _slides.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;

    return AppBackground(
      strong: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const AppLogoTile(),
                    const SizedBox(width: AppSpace.m),
                    Text(
                      'IbnSina Pharma',
                      style: AppText.heading.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _SlideView(slide: _slides[index]);
                    },
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                Row(
                  children: [
                    for (int i = 0; i < _slides.length; i++) ...[
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _currentPage ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? AppColors.primary
                              : AppColors.dotInactive,
                          borderRadius: AppRadius.fullBorder,
                        ),
                      ),
                      if (i < _slides.length - 1)
                        const SizedBox(width: AppSpace.s),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                AppButton(
                  label: isLastPage ? 'Get started' : 'Next',
                  onPressed: _onPrimaryPressed,
                ),
                const SizedBox(height: AppSpace.xs),
                Center(
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSpace.touchTarget * 2,
                        AppSpace.touchTarget,
                      ),
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(
                      'Skip',
                      style: AppText.label.copyWith(color: AppColors.primary),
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
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.onboardingFrameFill,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.surface, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  slide.icon,
                  size: AppSpace.xxl * 2,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSpace.m),
                Text(
                  slide.placeholderLabel,
                  style: AppText.label.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        Text(
          slide.title,
          style: AppText.title,
        ),
        const SizedBox(height: AppSpace.s),
        Text(
          slide.subtitle,
          style: AppText.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
