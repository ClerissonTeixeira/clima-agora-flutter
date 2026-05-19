import 'package:flutter/material.dart';
import 'package:flutter_application/domain/providers/weather_provider.dart';
import 'package:flutter_application/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows error state when weather is unavailable', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherProvider.overrideWith((ref) async {
            throw Exception('Weather unavailable');
          }),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('Weather unavailable'), findsOneWidget);
  });
}
