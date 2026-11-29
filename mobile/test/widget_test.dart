import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app.dart';

void main() {
  testWidgets('MotoTrack app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MotoTrackApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
