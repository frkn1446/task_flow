import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/widgets/animated_entry_list.dart';

Widget _host(List<String> ids, {Map<String, String>? labels}) => MaterialApp(
  home: Scaffold(
    body: AnimatedEntryList(
      entries: [
        for (final id in ids)
          AnimatedEntry(
            id,
            SizedBox(height: 40, child: Text(labels?[id] ?? id)),
          ),
      ],
    ),
  ),
);

/// The ids that are on screen, top to bottom.
List<String> _onScreen(WidgetTester tester, Iterable<String> candidates) {
  final shown = [
    for (final id in candidates)
      if (find.text(id).evaluate().isNotEmpty)
        (id, tester.getTopLeft(find.text(id)).dy),
  ]..sort((x, y) => x.$2.compareTo(y.$2));
  return [for (final (id, _) in shown) id];
}

void main() {
  testWidgets('shows its entries in order', (tester) async {
    await tester.pumpWidget(_host(['a', 'b', 'c']));
    expect(_onScreen(tester, ['a', 'b', 'c']), ['a', 'b', 'c']);
  });

  testWidgets('a removed entry slides out over 400 ms, then is gone', (
    tester,
  ) async {
    await tester.pumpWidget(_host(['a', 'b', 'c']));
    await tester.pumpWidget(_host(['a', 'c']));
    await tester.pump(const Duration(milliseconds: 100));
    // Still on its way out.
    expect(find.text('b'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('b'), findsNothing);
    expect(find.text('c'), findsOneWidget);
  });

  testWidgets('a new entry grows in over 300 ms', (tester) async {
    await tester.pumpWidget(_host(['a', 'c']));
    await tester.pumpWidget(_host(['a', 'b', 'c']));
    await tester.pump(const Duration(milliseconds: 150));
    final growing = find
        .ancestor(of: find.text('b'), matching: find.byType(ClipRect))
        .first;
    expect(tester.getSize(growing).height, lessThan(40));
    expect(tester.widget<ClipRect>(growing).clipBehavior, Clip.hardEdge);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('b')).height, lessThanOrEqualTo(40));
    // Done growing: nothing cuts the shadow of a card row.
    expect(tester.widget<ClipRect>(growing).clipBehavior, Clip.none);
    expect(_onScreen(tester, ['a', 'b', 'c']), ['a', 'b', 'c']);
  });

  testWidgets('an entry with the same id is rebuilt in place', (tester) async {
    await tester.pumpWidget(_host(['a', 'b']));
    await tester.pumpWidget(_host(['a', 'b'], labels: {'b': 'B!'}));
    expect(find.text('B!'), findsOneWidget);
    expect(find.text('b'), findsNothing);
  });

  testWidgets('an entry that changes place is put back at its new place', (
    tester,
  ) async {
    await tester.pumpWidget(_host(['a', 'b', 'c']));
    await tester.pumpWidget(_host(['b', 'c', 'a']));
    await tester.pumpAndSettle();
    expect(_onScreen(tester, ['a', 'b', 'c']), ['b', 'c', 'a']);
  });

  testWidgets('many changes at once end in the right list', (tester) async {
    await tester.pumpWidget(_host(['a', 'b', 'c', 'd']));
    await tester.pumpWidget(_host(['e', 'd', 'a', 'f']));
    await tester.pumpAndSettle();
    expect(_onScreen(tester, ['a', 'b', 'c', 'd', 'e', 'f']), [
      'e',
      'd',
      'a',
      'f',
    ]);
  });
}
