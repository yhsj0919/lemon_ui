import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';

void main() {
  test('banner themes and device sizes copy, merge, lerp and compare', () {
    const a = HyperBannerBadgeStyle(
      bandWidth: 20,
      padding: 4,
      backgroundColor: Color(0xFFFF7D00),
    );
    final b = a.copyWith(bandWidth: 28);
    expect(a.copyWith(), a);
    expect(a.copyWith().hashCode, a.hashCode);
    expect(a.merge(const HyperBannerBadgeStyle()).bandWidth, 20);
    expect(HyperBannerBadgeStyle.lerp(a, b, .5).bandWidth, 24);
    final theme = HyperThemeData.light().copyWith(
      bannerBadgeTheme: const HyperBannerBadgeThemeData(style: a),
    );
    expect(theme.copyWith().bannerBadgeTheme.style, a);
    expect(theme.copyWith(), theme);
    expect(theme.copyWith().hashCode, theme.hashCode);
    expect(
      theme
          .lerp(
            theme.copyWith(
              bannerBadgeTheme: HyperBannerBadgeThemeData(style: b),
            ),
            .5,
          )
          .bannerBadgeTheme
          .style
          .bandWidth,
      24,
    );
    for (final sizes in [
      const HyperSizeScheme.phone(),
      const HyperSizeScheme.tablet(),
      const HyperSizeScheme.desktop(),
      const HyperSizeScheme.watch(),
    ]) {
      expect(sizes.bannerBadge.bandWidth, sizes.badge.contentHeight);
      final overridden = sizes.copyWith(
        bannerBadge: sizes.bannerBadge.copyWith(bandWidth: 30),
      );
      expect(overridden.bannerBadge.bandWidth, 30);
      expect(HyperSizeScheme.lerp(sizes, overridden, 1), overridden);
      expect(overridden.copyWith(), overridden);
    }
  });

  for (final device in HyperDeviceType.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
        'four corners retain interaction and semantics on $device at $scale',
        (tester) async {
          var taps = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: HyperDeviceDetector(
                deviceType: device,
                builder: (_, _, child) =>
                    HyperTheme(data: HyperThemeData.light(), child: child!),
                child: MediaQuery(
                  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                  child: Scaffold(
                    body: Wrap(
                      children: [
                        for (final corner in [
                          HyperBadgePosition.topLeft,
                          HyperBadgePosition.topRight,
                          HyperBadgePosition.bottomLeft,
                          HyperBadgePosition.bottomRight,
                        ])
                          HyperBannerBadge(
                            label: '断电',
                            position: corner,
                            color: const Color(0xFFFF7D00),
                            child: HyperCard(
                              width: 140,
                              height: 120,
                              onTap: () => taps++,
                              child: const Text('设备'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.bySemanticsLabel('断电'), findsNWidgets(4));
          await tester.tap(find.text('设备').first);
          await tester.pumpAndSettle();
          expect(taps, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'local and instance style inherit; rounded ribbon retains card shadow',
    (tester) async {
      final font = File('C:/Windows/Fonts/msyh.ttc');
      if (font.existsSync()) {
        await tester.runAsync(() async {
          final loader = FontLoader('RibbonReview')
            ..addFont(
              Future.value(ByteData.sublistView(await font.readAsBytes())),
            );
          await loader.load();
        });
      }
      final boundary = GlobalKey();
      var visible = true;
      Widget app() => MaterialApp(
        home: HyperTheme(
          data: HyperThemeData.light().copyWith(
            bannerBadgeTheme: const HyperBannerBadgeThemeData(
              style: HyperBannerBadgeStyle(
                backgroundColor: Color(0xFF00FF00),
                bandWidth: 28,
                textStyle: TextStyle(fontFamily: 'RibbonReview'),
              ),
            ),
          ),
          child: HyperBannerBadgeTheme(
            data: const HyperBannerBadgeThemeData(
              style: HyperBannerBadgeStyle(foregroundColor: Color(0xFFFFFFFF)),
            ),
            child: Scaffold(
              body: RepaintBoundary(
                key: boundary,
                child: SizedBox(
                  width: 456,
                  height: 300,
                  child: ColoredBox(
                    color: Colors.white,
                    child: Center(
                      child: HyperBannerBadge(
                        label: '断电',
                        color: const Color(0xFFFF7D00),
                        visible: visible,
                        child: HyperCard(
                          width: 418,
                          height: 226,
                          style: HyperCardStyle(
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                offset: Offset(0, 8),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Text(
                            '设备名称',
                            style: TextStyle(fontFamily: 'RibbonReview'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final scope = tester.element(find.byType(HyperBannerBadge));
      final cardElement = tester.element(find.byType(HyperCard));
      expect(HyperBannerBadgeTheme.of(scope).style.bandWidth, 28);
      expect(
        HyperBannerBadgeTheme.of(scope).style.foregroundColor,
        const Color(0xFFFFFFFF),
      );
      final renderer = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundary),
      );
      final image = (await tester.runAsync(
        () => renderer.toImage(pixelRatio: 1),
      ))!;
      final bytes = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      Color pixel(int x, int y) {
        final i = (y * image.width + x) * 4;
        return Color.fromARGB(
          bytes.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      expect(
        pixel(435, 38),
        isNot(const Color(0xFFFF7D00)),
      ); // clipped outside the corner
      expect(pixel(411, 42), const Color(0xFFFF7D00));
      expect(pixel(220, 267), isNot(const Color(0xFFFFFFFF)));
      final png = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.png),
      ))!;
      Directory('.dart_tool/banner-review').createSync(recursive: true);
      File('.dart_tool/banner-review/banner.png')
          .writeAsBytesSync(png.buffer.asUint8List());
      image.dispose();
      visible = false;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('断电'), findsNothing);
      expect(find.text('设备名称'), findsOneWidget);
      expect(tester.element(find.byType(HyperCard)), same(cardElement));
      expect(tester.takeException(), isNull);
    },
  );
}
