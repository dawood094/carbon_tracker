import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:carbon_tracker/main.dart';
import 'package:carbon_tracker/models/app_state.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const CarbonTrackerApp(),
      ),
    );
  });
}
