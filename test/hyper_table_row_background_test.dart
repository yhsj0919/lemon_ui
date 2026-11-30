import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'row background and progress cover controls and pinned columns in $direction',
      (tester) async {
        final boundaryKey = GlobalKey();
        final columns = [
          HyperTableColumn<String>(
            id: 'name',
            title: '名称',
            value: (row) => row,
            width: 100,
            pin: HyperTableColumnPin.start,
          ),
          HyperTableColumn<String>(
            id: 'other',
            title: '内容',
            value: (_) => '',
            widthMode: HyperTableColumnWidthMode.flex,
          ),
        ];
        Widget app({
          double progress = .5,
          bool highlighted = false,
          bool selected = false,
          bool transparent = false,
        }) => MaterialApp(
          home: HyperTheme(
            data: HyperThemeData.light(),
            child: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: RepaintBoundary(
                  key: boundaryKey,
                  child: SizedBox(
                    width: 600,
                    height: 400,
                    child: HyperTable<String>(
                      columns: columns,
                      rows: const ['r1', 'r2'],
                      rowKey: (row) => row,
                      striped: true,
                      reorderableRows: true,
                      onRowsReordered: (_) {},
                      selectionMode: HyperTableSelectionMode.multiple,
                      onSelectionChanged: (_) {},
                      selectedKeys: {if (selected) 'r1'},
                      highlightedKeys: {if (highlighted) 'r1'},
                      rowBackground: (row) => transparent
                          ? Colors.transparent
                          : row == 'r1'
                          ? const Color(0xFFF44336)
                          : null,
                      rowProgress: (row) => row == 'r1'
                          ? HyperTableRowProgress(
                              value: progress,
                              color: const Color(0xFFFF9800),
                            )
                          : null,
                      style: const HyperTableStyle(
                        background: Color(0xFFFFFFFF),
                        stripeBackground: Color(0xFFFFEB3B),
                        highlightedBackground: Color(0xFF4CAF50),
                        selectedBackground: Color(0xFF2196F3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        Future<Color> pixel(double x, String row) async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(boundaryKey),
          );
          final point =
              boundary.globalToLocal(tester.getTopLeft(find.text(row))) +
              Offset(
                x -
                    boundary
                        .globalToLocal(tester.getTopLeft(find.text(row)))
                        .dx,
                -10,
              );
          final image = (await tester.runAsync(
            () => boundary.toImage(pixelRatio: 1),
          ))!;
          final bytes = (await tester.runAsync(
            () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
          ))!;
          final offset =
              (point.dy.round() * image.width + point.dx.round()) * 4;
          final color = Color.fromARGB(
            bytes.getUint8(offset + 3),
            bytes.getUint8(offset),
            bytes.getUint8(offset + 1),
            bytes.getUint8(offset + 2),
          );
          image.dispose();
          return color;
        }

        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(
          await pixel(120, 'r1'),
          direction == TextDirection.ltr
              ? const Color(0xFFFF9800)
              : const Color(0xFFF44336),
        );
        expect(
          await pixel(480, 'r1'),
          direction == TextDirection.ltr
              ? const Color(0xFFF44336)
              : const Color(0xFFFF9800),
        );
        expect(await pixel(120, 'r2'), const Color(0xFFFFEB3B));
        await tester.pumpWidget(app(progress: 1));
        await tester.pumpAndSettle();
        for (final x in [8.0, 64.0, 140.0, 320.0, 480.0, 592.0]) {
          expect(await pixel(x, 'r1'), const Color(0xFFFF9800));
        }
        await tester.pumpWidget(app(highlighted: true));
        await tester.pumpAndSettle();
        expect(await pixel(64, 'r1'), const Color(0xFF4CAF50));
        expect(await pixel(480, 'r1'), const Color(0xFF4CAF50));
        await tester.pumpWidget(app(highlighted: true, selected: true));
        await tester.pumpAndSettle();
        expect(await pixel(64, 'r1'), const Color(0xFF2196F3));
        expect(await pixel(480, 'r1'), const Color(0xFF2196F3));
        await tester.pumpWidget(app(progress: 0, transparent: true));
        await tester.pumpAndSettle();
        expect(await pixel(120, 'r1'), const Color(0xFFFFFFFF));
        expect(await pixel(120, 'r2'), const Color(0xFFFFFFFF));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
