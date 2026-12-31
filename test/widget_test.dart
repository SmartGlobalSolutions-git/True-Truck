import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:truetruck/common_screens/login_screen.dart';
import 'package:truetruck/common_screens/onboarding_screen.dart';
import 'package:truetruck/common_screens/splash_screen.dart';
import 'package:truetruck/main.dart';
import 'package:truetruck/services/app_session.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    AppSession.skipPlatformPluginsForTest = true;
  });

  testWidgets('App opens on SplashScreen and transitions to OnboardingScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(SplashScreen.splashDelay);
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
