import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_hotel/main.dart';
import 'package:flutter_hotel/screens/home_screen.dart';
import 'package:flutter_hotel/screens/login_screen.dart';
import 'package:flutter_hotel/services/app_controller.dart';
import 'package:flutter_hotel/widgets/app_scope.dart';

void main() {
  testWidgets('splash opens the validated login screen', (tester) async {
    await tester.pumpWidget(DreamStayApp(controller: AppController()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Explore as guest'), findsOneWidget);
  });

  testWidgets('home dashboard shows hotel discovery content', (tester) async {
    await tester.pumpWidget(
      AppScope(
        controller: AppController(),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Find Your Perfect Hotel'), findsOneWidget);
    expect(find.text('Explore Categories'), findsOneWidget);
  });
}
