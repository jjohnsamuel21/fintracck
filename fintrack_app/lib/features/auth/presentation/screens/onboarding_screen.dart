import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../navigation/app_router.dart';
import '../../../../shared/widgets/ft_button.dart';

class _OnboardingPage {
  final String title;
  final String subtitle;
  final Color iconColor;
  final IconData icon;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.icon,
  });
}

const _pages = [
  _OnboardingPage(
    title: 'Unify Your Money',
    subtitle: 'See all accounts, all banks, one view.',
    iconColor: AppColors.accent,
    icon: Icons.account_balance_wallet_outlined,
  ),
  _OnboardingPage(
    title: 'Insights That Matter',
    subtitle: 'AI-powered analysis personalised for you.',
    iconColor: AppColors.investment,
    icon: Icons.insights_outlined,
  ),
  _OnboardingPage(
    title: 'Finance as a Family',
    subtitle: 'Share visibility, not passwords.',
    iconColor: AppColors.income,
    icon: Icons.people_outline,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: Text(
                  'Skip',
                  style: AppTypography.labelLarge
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, i) =>
                    _OnboardingPageView(page: _pages[i]),
              ),
            ),

            // Dot indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.accent
                        : AppColors.borderLight,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH),
              child: FTButton(
                label: _currentPage < _pages.length - 1
                    ? 'Next'
                    : 'Get Started',
                onPressed: _next,
              ),
            ),

            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  final _OnboardingPage page;
  const _OnboardingPageView({required this.page});

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: page.iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(page.icon, size: 72, color: page.iconColor),
            )
                .animate()
                .scale(
                  begin: const Offset(0.85, 0.85),
                  duration: 500.ms,
                  curve: Curves.easeOut,
                ),

            const SizedBox(height: AppSpacing.xxxl),

            Text(
              page.title,
              style: AppTypography.displayMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

            const SizedBox(height: AppSpacing.md),

            Text(
              page.subtitle,
              style: AppTypography.bodyLarge
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
          ],
        ),
      );
}
