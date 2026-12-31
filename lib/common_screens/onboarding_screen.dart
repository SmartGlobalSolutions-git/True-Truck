import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/common_screens/login_screen.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/services/translation_service.dart';

class OnboardingItem {
  const OnboardingItem({
    required this.image,
    required this.curveImage,
    required this.titlePrefix,
    required this.titleHighlight,
    required this.description,
  });

  final String image;
  final String curveImage;
  final String titlePrefix;
  final String titleHighlight;
  final String description;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinish});

  final VoidCallback? onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingItem> _pages = [
    OnboardingItem(
      image: 'assets/login_images/onboard1.png',
      curveImage: 'assets/login_images/curve2.png',
      titlePrefix: 'Move Your',
      titleHighlight: 'Goods Easily',
      description:
          'Find verified trucks nearby and connect with owners for easy transport.',
    ),
    OnboardingItem(
      image: 'assets/login_images/onboard2.png',
      curveImage: 'assets/login_images/curve1.png',
      titlePrefix: 'Trucks for',
      titleHighlight: 'Every Need',
      description:
          'Choose from mini trucks, tempo, 6 wheeler, 10 wheeler and more for local or outstation trips.',
    ),
    OnboardingItem(
      image: 'assets/login_images/onboard3.png',
      curveImage: 'assets/login_images/curve3.png',
      titlePrefix: 'Connect &',
      titleHighlight: 'Grow Together',
      description:
          'Connect customers and truck owners for reliable transport solutions and business growth',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _navigateToRoleSelection() {
    if (widget.onFinish != null) {
      widget.onFinish!();
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final bool isLastPage = _currentPage == _pages.length - 1;

    return ListenableBuilder(
      listenable: TranslationService.instance,
      builder: (context, _) {
        final TranslationService ts = TranslationService.instance;
        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 80 || constraints.maxHeight < 120) {
              return const SizedBox.shrink();
            }
            return Stack(
              children: [
            // 1. PageView for swiping across onboarding pages
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final OnboardingItem page = _pages[index];

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Top Truck Photo (covers down to 75% behind the curve)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 0.75.sh,
                      child: Image.asset(
                        page.image,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),

                    // White fill below all curve dips
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 0.25.sh,
                      child: const ColoredBox(color: Colors.white),
                    ),

                    // Curve overlay image with built-in wave shadow
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Image.asset(
                        page.curveImage,
                        width: 1.sw,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.topCenter,
                      ),
                    ),

                    // Top bar: TrueTruck logo (left) + Skip button (right, pages 1 & 2)
                    Positioned(
                      top: statusBarHeight + 10.h,
                      left: 20.w,
                      right: 20.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Image.asset(
                              'assets/login_images/logo.png',
                              height: 38.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                          if (index < _pages.length - 1) ...[
                            SizedBox(width: 8.w),
                            Flexible(
                              fit: FlexFit.loose,
                              child: GestureDetector(
                                onTap: _navigateToRoleSelection,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    ts.tr('Skip'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: ts.fontSize(13).sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Fixed-position Headline & Content inside the white curved area
                    Positioned(
                      left: 24.w,
                      right: 24.w,
                      bottom: 0,
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 130.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                ts.tr(page.titlePrefix),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: ts.fontSize(24).sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  height: 1.25,
                                ),
                              ),
                              ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (bounds) => AppColors
                                    .headlineGradient
                                    .createShader(bounds),
                                child: Text(
                                  ts.tr(page.titleHighlight),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(24).sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              SizedBox(
                                height: 68.h,
                                child: Text(
                                  ts.tr(page.description),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: ts.fontSize(14).sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // 2. Fixed Bottom Bar: Scrollable Indicators & Get Started Button
            Positioned(
              left: 20.w,
              right: 20.w,
              bottom: 24.h,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (index) {
                          final bool isActive = index == _currentPage;
                          return GestureDetector(
                            onTap: () => _goToPage(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: EdgeInsets.symmetric(horizontal: 4.w),
                              width: 34.w,
                              height: 5.h,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.primaryColor
                                    : AppColors.inactiveIndicatorColor,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    AnimatedOpacity(
                      opacity: isLastPage ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: IgnorePointer(
                        ignoring: !isLastPage,
                        child: SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: _navigateToRoleSelection,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            child: Text(
                              ts.tr('Get Started'),
                              style: GoogleFonts.poppins(
                                fontSize: ts.fontSize(16).sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
          },
        ),
      ),
    );
      },
    );
  }
}
