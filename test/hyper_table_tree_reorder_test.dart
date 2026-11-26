import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';
import 'package:trina_grid/trina_grid.dart' as trina;

typedef RowDrag = ({Object owner, trina.TrinaRow row});

const children = {
  'A': ['a1', 'a2'],
  'a1': ['grandchild'],
  'B': ['b1', 'b2'],
};
String keyOf(String row) => row;
List<String> childrenOf(String row) => children[row] ?? const [];

Widget host(Widget table) => MaterialApp(
  home: HyperTheme(
    data: HyperThemeData.light(),
    duration: Duration.zero,
    child: Scaffold(body: SizedBox(width: 640, height: 600, child: table)),
  ),
);
trina.TrinaGridStateManager manager(WidgetTester tester) => tester
    .state<trina.TrinaGridState>(find.byType(trina.TrinaGrid))
    .stateManager;
List<String> order(WidgetTester tester) =>
    manager(tester).rows.map((r) => r.data as String).toList();
List<HyperTableColumn<String>> columns() => [
  HyperTableColumn(id: 'name', title: '节点', value: (row) => row, width: 400),
];

Future<void> drag(WidgetTester tester, String source, String target) async {
  final handle = find.byWidgetPredicate(
    (w) => w is Draggable<RowDrag> && w.data?.row.data == source,
  );
  final gesture = await tester.startGesture(tester.getCenter(handle));
  await gesture.moveBy(const Offset(0, 12));
  await tester.pump();
  await gesture.moveTo(tester.getCenter(find.text(target).first));
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'collapsed subtrees survive root reordering and later expansion',
    (tester) async {
      await tester.pumpWidget(
        host(
          HyperTable<String>(
            rows: const ['A', 'B'],
            columns: columns(),
            rowKey: keyOf,
            childrenBuilder: childrenOf,
            reorderableRows: true,
            onSiblingRowsReordered: (_, siblings) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await drag(tester, 'A', 'B');
      expect(order(tester), ['B', 'A']);
      final expand = find.byWidgetPredicate(
        (w) => w is HyperIconButton && w.tooltip == '展开子级',
      );
      await tester.tap(expand.last);
      await tester.pumpAndSettle();
      expect(order(tester), ['B', 'A', 'a1', 'a2']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('flat row reordering still emits the existing callback', (
    tester,
  ) async {
    List<String>? saved;
    await tester.pumpWidget(
      host(
        HyperTable<String>(
          rows: const ['a', 'b', 'c'],
          columns: columns(),
          rowKey: keyOf,
          reorderableRows: true,
          onRowsReordered: (rows) => saved = rows,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await drag(tester, 'a', 'c');
    expect(order(tester), ['b', 'c', 'a']);
    expect(saved, ['b', 'c', 'a']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('paginated tree has no reorder handles', (tester) async {
    await tester.pumpWidget(
      host(
        HyperTable<String>(
          rows: const ['A', 'B'],
          columns: columns(),
          rowKey: keyOf,
          childrenBuilder: childrenOf,
          expandedKeys: const {'A'},
          paginateLocalRows: true,
          pageSize: 1,
          reorderableRows: true,
          onSiblingRowsReordered: (_, siblings) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Draggable<RowDrag>), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sibling moves retain descendants, selection and parent boundaries',
    (tester) async {
      final events = <(String?, List<String>)>[];
      var flatCallbacks = 0;
      await tester.pumpWidget(
        host(
          HyperTable<String>(
            rows: const ['A', 'B'],
            columns: columns(),
            rowKey: keyOf,
            childrenBuilder: childrenOf,
            expandedKeys: const {'A', 'a1', 'B'},
            reorderableRows: true,
            selectionMode: HyperTableSelectionMode.multiple,
            selectedKeys: const {'a1'},
            onRowsReordered: (_) => flatCallbacks++,
            onSiblingRowsReordered: (parent, siblings) =>
                events.add((parent, siblings)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final initial = order(tester);
      await drag(tester, 'a2', 'b2');
      expect(order(tester), initial);
      expect(events, isEmpty);
      await drag(tester, 'A', 'a2');
      expect(order(tester), initial);
      expect(events, isEmpty);
      await drag(tester, 'a1', 'a2');
      expect(events.single.$1, 'A');
      expect(events.single.$2, ['a2', 'a1']);
      expect(() => events.single.$2.add('x'), throwsUnsupportedError);
      expect(order(tester), ['A', 'a2', 'a1', 'grandchild', 'B', 'b1', 'b2']);
      expect(
        manager(tester).rows.firstWhere((r) => r.data == 'a1').checked,
        isTrue,
      );
      await drag(tester, 'A', 'B');
      expect(events.last.$1, isNull);
      expect(events.last.$2, ['B', 'A']);
      expect(order(tester), ['B', 'b1', 'b2', 'A', 'a2', 'a1', 'grandchild']);
      expect(flatCallbacks, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('loaded asynchronous siblings can reorder without refetching', (
    tester,
  ) async {
    var requests = 0;
    List<String>? saved;
    await tester.pumpWidget(
      host(
        HyperTable<String>(
          rows: const ['A'],
          columns: columns(),
          rowKey: keyOf,
          hasChildren: (row) => row == 'A',
          expandedKeys: const {'A'},
          childrenLoader: (_) async {
            requests++;
            return ['a1', 'a2'];
          },
          reorderableRows: true,
          onSiblingRowsReordered: (parent, siblings) => saved = siblings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await drag(tester, 'a2', 'a1');
    expect(saved, ['a2', 'a1']);
    expect(order(tester), ['A', 'a2', 'a1']);
    expect(requests, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sorting disables tree dragging until cleared', (tester) async {
    final controller = HyperTableController();
    await tester.pumpWidget(
      host(
        HyperTable<String>(
          controller: controller,
          rows: const ['A', 'B'],
          columns: columns(),
          rowKey: keyOf,
          childrenBuilder: childrenOf,
          expandedKeys: const {'A'},
          reorderableRows: true,
          onSiblingRowsReordered: (_, siblings) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Draggable<RowDrag>), findsWidgets);
    controller.sort(
      const HyperTableSort('name', HyperTableSortDirection.ascending),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Draggable<RowDrag>), findsNothing);
    controller.sort(null);
    await tester.pumpAndSettle();
    expect(find.byType(Draggable<RowDrag>), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
