import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mobile/app.dart';
import 'package:mobile/features/onboarding/pages/splash_page.dart';
import 'package:mobile/features/onboarding/pages/welcome_page.dart';

import 'package:flutter/material.dart';

void main() {
  testWidgets('MotoTrack starts with splash page', (WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(const MotoTrackApp());

    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);

    await tester.pumpWidget(const SizedBoxForTest());
  });
}

class SizedBoxForTest extends StatelessWidget {
  const SizedBoxForTest({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
