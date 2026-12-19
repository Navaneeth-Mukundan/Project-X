import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/core/theme/colors.dart';
import 'package:project_x/core/widgets/widgets.dart';
import 'package:project_x/shared/models/status.dart';

Widget _wrap(Widget c) => MaterialApp(home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: c)));

final _turn = find.descendant(of: find.byType(XSpinner), matching: find.byType(RotationTransition));

void main() {
  testWidgets('XButton loading shows the spinner, not a progress dot', (t) async {
    await t.pumpWidget(_wrap(XButton(label: 'Go', loading: true, onPressed: () {})));
    expect(find.byType(XSpinner), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Go'), findsNothing);
    // It turns.
    final before = t.widget<RotationTransition>(_turn).turns.value;
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<RotationTransition>(_turn).turns.value, isNot(before));
  });

  testWidgets('XSpinner holds still with reduce motion', (t) async {
    await t.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: _wrap(const XSpinner(color: Colors.white)),
    ));
    final before = t.widget<RotationTransition>(_turn).turns.value;
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<RotationTransition>(_turn).turns.value, before);
  });

  testWidgets('disabled XButton: surface2 background, textFaint label (every kind)', (t) async {
    for (final k in XButtonKind.values) {
      await t.pumpWidget(_wrap(XButton(label: 'Off', kind: k, onPressed: null)));
      final style = t.widget<TextButton>(find.byType(TextButton)).style!;
      expect(style.backgroundColor!.resolve({}), XColors.surface2, reason: '$k');
      final label = t.widget<Text>(find.text('Off'));
      expect(label.style!.color, XColors.textFaint, reason: '$k');
    }
  });

  testWidgets('SparkBars: status color on every bar, opacity 40% → 100%', (t) async {
    await t.pumpWidget(_wrap(const SparkBars(values: [0.4, 0.5, 0.6, 0.8, 1.0], status: Status.watch)));
    final boxes = t.widgetList<Container>(find.descendant(
      of: find.byType(SparkBars), matching: find.byType(Container)));
    final alphas = [
      for (final c in boxes)
        if ((c.decoration as BoxDecoration).color != null) (c.decoration as BoxDecoration).color!
    ];
    expect(alphas, hasLength(5));
    for (final a in alphas) {
      expect(a.withValues(alpha: 1), XColors.watch);
    }
    expect(alphas.first.a, closeTo(0.4, 0.01));
    expect(alphas.last.a, closeTo(1.0, 0.01));
    for (var i = 1; i < alphas.length; i++) {
      expect(alphas[i].a, greaterThan(alphas[i - 1].a));
    }
  });
}
