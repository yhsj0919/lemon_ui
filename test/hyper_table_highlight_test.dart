import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';

const tint = Color(0xFFE6F7EF);
const accent = Color(0xFF00B42A);

void main() {
  test(
    'highlight style supports merge, copying, interpolation and equality',
    () {
      const a = HyperTableStyle(
        highlightedBackground: tint,
        highlightedForeground: Colors.black,
        highlightedBorder: BorderSide(color: accent, width: 3),
      );
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
      expect(const HyperTableStyle().merge(a), a);
      final b = a.copyWith(
        highlightedBackground: Colors.white,
        highlightedBorder: const BorderSide(color: accent, width: 1),
      );
      expect(
        HyperTableStyle.lerp(a, b, .5).highlightedBackground,
        Color.lerp(tint, Colors.white, .5),
      );
      expect(HyperTableStyle.lerp(a, b, .5).highlightedBorder!.width, 2);
    },
  );

  for (final direction in TextDirection.values) {
    testWidgets(
      'highlight spans controls and frozen cells with a single leading marker: $direction',
      (tester) async {
        final capture = GlobalKey();
        final columns = <HyperTableColumn<String>>[
          HyperTableColumn(
            id: 'name',
            title: '客户',
            value: (row) => row,
            width: 100,
            pin: HyperTableColumnPin.start,
          ),
          HyperTableColumn(
            id: 'detail',
            title: '内容',
            value: (row) => row,
            width: 500,
          ),
          HyperTableColumn(
            id: 'end',
            title: '状态',
            value: (row) => row,
            width: 80,
            pin: HyperTableColumnPin.end,
          ),
        ];
        Widget app(
          Set<Object> highlighted, {
          Set<Object> selected = const {},
        }) => MaterialApp(
          home: HyperTheme(
            data: HyperThemeData.light(),
            duration: Duration.zero,
            child: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: RepaintBoundary(
                  key: capture,
                  child: SizedBox(
                    width: 640,
                    height: 220,
                    child: HyperTable<String>(
                      columns: columns,
                      rows: const ['a', 'b'],
                      rowKey: (row) => row,
                      highlightedKeys: highlighted,
                      selectedKeys: selected,
                      selectionMode: HyperTableSelectionMode.multiple,
                      reorderableRows: true,
                      onRowsReordered: (_) {},
                      embedded: true,
                      style: const HyperTableStyle(
                        rowHeight: 52,
                        headerHeight: 40,
                        controlColumnWidth: 40,
                        borderWidth: 0,
                        highlightedBackground: tint,
                        highlightedBorder: BorderSide(color: accent, width: 3),
                        selectedBackground: Colors.blue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        Future<List<Color>> samples() async {
          final boundary =
              capture.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final image = (await tester.runAsync(
            () => boundary.toImage(pixelRatio: 1),
          ))!;
          final bytes = (await tester.runAsync(
            () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
          ))!;
          Color pixel(int x) {
            final dx = direction == TextDirection.ltr ? x : 639 - x;
            final index = (50 * image.width + dx) * 4;
            return Color.fromARGB(
              bytes.getUint8(index + 3),
              bytes.getUint8(index),
              bytes.getUint8(index + 1),
              bytes.getUint8(index + 2),
            );
          }

          final result = [
            for (final x in [1, 10, 50, 100, 220, 620]) pixel(x),
          ];
          image.dispose();
          return result;
        }

        await tester.pumpWidget(app({'a'}));
        await tester.pumpAndSettle();
        expect(await samples(), [accent, tint, tint, tint, tint, tint]);
        await tester.pumpWidget(app({'a'}, selected: {'a'}));
        await tester.pumpAndSettle();
        expect(
          (await samples()).skip(1),
          everyElement(const Color(0xFF2196F3)),
        );
        await tester.pumpWidget(app({}));
        await tester.pumpAndSettle();
        expect(await samples(), everyElement(isNot(tint)));
        await tester.pumpWidget(app({'a'}));
        await tester.pumpAndSettle();
        expect(await samples(), [accent, tint, tint, tint, tint, tint]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
