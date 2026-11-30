import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lemon_ui/lemon_ui.dart';
import 'package:lemon_ui_example/editor/editor_theme_document.dart';
import 'package:lemon_ui_example/editor/editor_dimension_limits.dart';
import 'package:lemon_ui_example/editor/editor_component_navigation.dart';
import 'package:lemon_ui_example/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'banner editor round trip preserves device and appearance ownership',
    () {
      final document = EditorThemeDocument();
      document.desktop.reviews.bannerBadge.height = 28;
      document.desktop.reviews.bannerBadge.paddingLeft = 5;
      document.desktop.reviews.bannerBadge.textStyleSize = 13;
      document.phone.reviews.bannerBadge.height = 24;
      document.light.reviews.bannerBadge.background = const EditorColor(
        argb: 0xFFFF7D00,
      );
      final copy = EditorThemeDocument.decode(document.encode());
      final light = copy.resolve(false);
      expect(light.sizes.desktop.bannerBadge.bandWidth, 28);
      expect(light.sizes.desktop.bannerBadge.padding, 5);
      expect(light.sizes.phone.bannerBadge.bandWidth, 24);
      expect(
        light.bannerBadgeTheme.style.backgroundColor,
        const Color(0xFFFF7D00),
      );
      expect(copy.resolve(true).bannerBadgeTheme.style.backgroundColor, isNull);
      expect(copy.encode(), document.encode());
      final large = editorBannerBadgeLimits(
        const Size(220, 144),
        const TextStyle(fontSize: 12),
        20,
        4,
      );
      final small = editorBannerBadgeLimits(
        const Size(120, 100),
        const TextStyle(fontSize: 12),
        20,
        4,
      );
      expect(large.bandWidth, greaterThan(small.bandWidth));
      expect(large.padding, large.padding.floorToDouble());
      expect(small.textSize, small.textSize.floorToDouble());
      copy.desktop.reviews.reset('bannerBadge');
      expect(
        copy.resolve(false).sizes.desktop.bannerBadge,
        HyperThemeData.light().sizes.desktop.bannerBadge,
      );
    },
  );

  testWidgets(
    'unconfirmed banner preview and settings build with integer inputs',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(1600, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LemonUiExampleApp());
      await tester.pumpAndSettle();
      tester
          .widget<EditorComponentNavigation>(
            find.byType(EditorComponentNavigation),
          )
          .onSelected('hyper-banner-badge');
      await tester.pumpAndSettle();
      expect(find.byType(HyperBannerBadge), findsWidgets);
      final field = find.byKey(const ValueKey('editor-number-缎带最小宽度'));
      tester
          .widget<HyperSlider>(
            find.descendant(of: field, matching: find.byType(HyperSlider)),
          )
          .onChanged!(23.7);
      await tester.pumpAndSettle();
      expect(find.text('缎带最小宽度  24'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
