import 'package:flutter/widgets.dart';

import '../../theme/core/hyper_theme.dart';
import 'hyper_banner_badge_style.dart';

@immutable
final class HyperBannerBadgeThemeData {
  const HyperBannerBadgeThemeData({this.style = const HyperBannerBadgeStyle()});
  final HyperBannerBadgeStyle style;
  HyperBannerBadgeThemeData copyWith({HyperBannerBadgeStyle? style}) =>
      HyperBannerBadgeThemeData(style: style ?? this.style);
  HyperBannerBadgeThemeData merge(HyperBannerBadgeThemeData other) =>
      HyperBannerBadgeThemeData(style: style.merge(other.style));
  static HyperBannerBadgeThemeData lerp(
    HyperBannerBadgeThemeData a,
    HyperBannerBadgeThemeData b,
    double t,
  ) => HyperBannerBadgeThemeData(
    style: HyperBannerBadgeStyle.lerp(a.style, b.style, t),
  );
  @override
  bool operator ==(Object other) =>
      other is HyperBannerBadgeThemeData && other.style == style;
  @override
  int get hashCode => style.hashCode;
}

class HyperBannerBadgeTheme extends StatelessWidget {
  const HyperBannerBadgeTheme({
    super.key,
    required this.data,
    required this.child,
  });
  final HyperBannerBadgeThemeData data;
  final Widget child;
  static HyperBannerBadgeThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BannerBadgeScope>()?.data ??
      HyperTheme.of(context).bannerBadgeTheme;
  @override
  Widget build(BuildContext context) =>
      _BannerBadgeScope(data: of(context).merge(data), child: child);
}

class _BannerBadgeScope extends InheritedTheme {
  const _BannerBadgeScope({required this.data, required super.child});
  final HyperBannerBadgeThemeData data;
  @override
  bool updateShouldNotify(_BannerBadgeScope oldWidget) =>
      data != oldWidget.data;
  @override
  Widget wrap(BuildContext context, Widget child) =>
      _BannerBadgeScope(data: data, child: child);
}
