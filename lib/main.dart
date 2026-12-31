import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truetruck/common_screens/onboarding_screen.dart';
import 'package:truetruck/common_screens/splash_screen.dart';
import 'package:truetruck/constants/app_colors.dart';
import 'package:truetruck/customer/customer_profile_screen.dart';
import 'package:truetruck/services/app_session.dart';
import 'package:truetruck/services/profile_api.dart';
import 'package:truetruck/services/translation_service.dart';
import 'package:truetruck/truck_owner/profile/personal_info_screen.dart';
import 'package:truetruck/widgets/bottomnav_customer.dart';
import 'package:truetruck/widgets/bottomnav_owner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  await AppSession.instance.init();
  await TranslationService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    if (AppSession.instance.isLoggedIn && AppSession.instance.userId != null) {
      ProfileApi.fetchProfile();
    }
  }

  Widget _resolvePostSplashScreen(BuildContext _) {
    final AppSession session = AppSession.instance;
    final UserRole? role = session.userRole;
    if (!session.isLoggedIn || role == null) {
      return const OnboardingScreen();
    }

    final bool profileComplete = session.hasCompletedMandatoryProfile(role);
    if (role == UserRole.truckOwner) {
      return profileComplete
          ? const OwnerBottomNav()
          : PersonalInfoScreen(initialPhoneNumber: session.mobile);
    }

    return profileComplete
        ? const CustomerBottomNav()
        : CustomerProfileScreen(initialPhoneNumber: session.mobile);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'TrueTruck',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primaryColor,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(),
            useMaterial3: true,
          ),
          home: child,
        );
      },
      child: SplashScreen(
        nextScreenBuilder: _resolvePostSplashScreen,
      ),
    );
  }
}
