import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/products/presentation/widgets/search_field.dart';

void main() {
  testWidgets('debounces search for 400 ms and clear sends an empty query',
      (tester) async {
    final queries = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SearchField(query: '', onChanged: queries.add),
      ),
    ));

    await tester.enterText(find.byType(TextField), 'phone');
    await tester.pump(const Duration(milliseconds: 399));
    expect(queries, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(queries, ['phone']);

    await tester.tap(find.byTooltip('Clear'));
    expect(queries, ['phone', '']);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });
}
