import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pgallary/main.dart';

void main() {
  testWidgets('Home screen shows the PGallary heading and top bar icons',
      (tester) async {
    await tester.pumpWidget(const PGallaryApp());

    expect(find.text('PGallary'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
  });
}
