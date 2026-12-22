import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/core/widgets/empty_view.dart';
import 'package:mini_shop_app/core/widgets/error_view.dart';

void main() {
  testWidgets('empty view shows helpful message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EmptyView())),
    );
    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('error view shows no-internet text and Retry works',
      (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Check your internet connection and try again.',
            noInternet: true,
            onRetry: () => retried++,
          ),
        ),
      ),
    );
    expect(find.text('No internet connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, 1);
  });

  testWidgets('error view shows generic title for server errors',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(message: 'Server problem', onRetry: () {}),
        ),
      ),
    );
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Server problem'), findsOneWidget);
  });
}
