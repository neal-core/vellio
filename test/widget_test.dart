// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
// import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vellio/components/submit_button.dart';

import 'package:vellio/screens/name_input_screen.dart';
import 'package:vellio/screens/track_method_screen.dart';

void main() {
  testWidgets("Landing screen renders accurately", (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    await tester.pumpWidget(const MaterialApp(home: NameInput()));
    final button = find.byType(LNSubmitButton);
    expect(button, findsOneWidget);
    await tester.enterText(find.byType(TextField), "Jim");
    await tester.pump();
    ElevatedButton subBtn = tester.widget(find.byType(ElevatedButton));
    expect(
      subBtn.onPressed,
      isNull,
      reason: "Name must be 4 or more characters",
    );
    await tester.enterText(find.byType(TextField), "Neal Watson");
    await tester.pump();
    subBtn = tester.widget(find.byType(ElevatedButton));
    expect(
      subBtn.onPressed,
      isNotNull,
      reason: "Characters inputted are greater than 4",
    );
    await tester.tap(find.text("Continue"));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Select your Primary Categories'),
      findsOneWidget,
    );
    ElevatedButton subCat = tester.widget(find.byType(ElevatedButton));
    expect(
      subCat.onPressed,
      isNull,
      reason: "Not enough categories are selected",
    );
    await tester.tap(find.textContaining("Groceries"));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining("ENT"));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining("Transport"));
    await tester.pumpAndSettle();
    subCat = tester.widget(find.byType(ElevatedButton));
    expect(
      subCat.onPressed,
      isNotNull,
      reason: "3 categories have been selected",
    );
    await tester.tap(find.textContaining("Continue"));
    await tester.pumpAndSettle();
  });
  testWidgets("The track methods behave accordingly", (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    await tester.pumpWidget(
      const MaterialApp(
        home: TrackMethodScreen(
          name: "Test",
          selectedCategories: ["Groceries", "ENT", "Transport"],
        ),
      ),
    );
    ElevatedButton sub = tester.widget(find.byType(ElevatedButton));
    expect(sub.onPressed, isNull, reason: "No method has been selected");
    await tester.tap(find.textContaining("Simple Manual Logging"));
    await tester.pump();
    sub = tester.widget(find.byType(ElevatedButton));
    expect(sub.onPressed, isNotNull, reason: "A method has been selected");
    final ctnBtn = find.textContaining("Continue");
    await tester.ensureVisible(ctnBtn);
    await tester.tap(ctnBtn);
    await tester.pumpAndSettle();
  });
}
