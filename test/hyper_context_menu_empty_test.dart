import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';

Widget host(Widget child) => MaterialApp(
  home: HyperTheme(
    data: HyperThemeData.light(),
    duration: Duration.zero,
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  for (final grouped in [false, true]) {
    testWidgets(
      'empty menu ignores pointer and keyboard triggers, groups=$grouped',
      (tester) async {
        var parentLongPresses = 0;
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await tester.pumpWidget(
          host(
            GestureDetector(
              onLongPress: () => parentLongPresses++,
              child: HyperContextMenu(
                groups: grouped
                    ? const [HyperMenuGroup(title: '空分组', items: [])]
                    : const [],
                child: Focus(
                  focusNode: focus,
                  child: const SizedBox(
                    width: 160,
                    height: 60,
                    child: Text('触发区'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('触发区'), buttons: kSecondaryMouseButton);
        await tester.pumpAndSettle();
        expect(find.byType(HyperMenu), findsNothing);
        await tester.longPress(find.text('触发区'));
        await tester.pumpAndSettle();
        expect(parentLongPresses, 1);
        expect(find.byType(HyperMenu), findsNothing);
        focus.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(find.byType(HyperMenu), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'groups with items open, clearing closes, repopulating stays closed until triggered',
    (tester) async {
      late StateSetter update;
      var populated = true;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, setState) {
              update = setState;
              return HyperContextMenu(
                groups: [
                  HyperMenuGroup(
                    title: '操作',
                    items: populated
                        ? const [
                            HyperMenuItem(
                              id: 'edit',
                              label: '编辑',
                              enabled: false,
                            ),
                          ]
                        : const [],
                  ),
                ],
                child: const Text('触发区'),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('触发区'), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      expect(find.text('编辑'), findsOneWidget);
      update(() => populated = false);
      await tester.pumpAndSettle();
      expect(find.byType(HyperMenu), findsNothing);
      update(() => populated = true);
      await tester.pumpAndSettle();
      expect(find.byType(HyperMenu), findsNothing);
      await tester.longPress(find.text('触发区'));
      await tester.pumpAndSettle();
      expect(find.text('编辑'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
