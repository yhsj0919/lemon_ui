import 'package:flutter/widgets.dart';

/// Explicit ribbon overrides; null fields inherit the theme and device sizes.
@immutable
final class HyperBannerBadgeStyle {
  const HyperBannerBadgeStyle({
    this.bandWidth,
    this.padding,
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.duration,
    this.curve,
  }) : assert(bandWidth == null || bandWidth >= 0),
       assert(padding == null || padding >= 0);
  final double? bandWidth, padding;
  final TextStyle? textStyle;
  final Color? backgroundColor, foregroundColor;
  final BorderRadiusGeometry? borderRadius;
  final Duration? duration;
  final Curve? curve;

  HyperBannerBadgeStyle copyWith({
    double? bandWidth,
    double? padding,
    TextStyle? textStyle,
    Color? backgroundColor,
    Color? foregroundColor,
    BorderRadiusGeometry? borderRadius,
    Duration? duration,
    Curve? curve,
  }) => HyperBannerBadgeStyle(
    bandWidth: bandWidth ?? this.bandWidth,
    padding: padding ?? this.padding,
    textStyle: textStyle ?? this.textStyle,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    foregroundColor: foregroundColor ?? this.foregroundColor,
    borderRadius: borderRadius ?? this.borderRadius,
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
  );
  HyperBannerBadgeStyle merge(HyperBannerBadgeStyle? other) => other == null
      ? this
      : copyWith(
          bandWidth: other.bandWidth,
          padding: other.padding,
          textStyle: other.textStyle,
          backgroundColor: other.backgroundColor,
          foregroundColor: other.foregroundColor,
          borderRadius: other.borderRadius,
          duration: other.duration,
          curve: other.curve,
        );
  static HyperBannerBadgeStyle lerp(
    HyperBannerBadgeStyle a,
    HyperBannerBadgeStyle b,
    double t,
  ) {
    double? scalar(double? x, double? y) =>
        x == null || y == null ? (t < .5 ? x : y) : x + (y - x) * t;
    return HyperBannerBadgeStyle(
      bandWidth: scalar(a.bandWidth, b.bandWidth),
      padding: scalar(a.padding, b.padding),
      textStyle: a.textStyle == null || b.textStyle == null
          ? (t < .5 ? a.textStyle : b.textStyle)
          : TextStyle.lerp(a.textStyle, b.textStyle, t),
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
      foregroundColor: Color.lerp(a.foregroundColor, b.foregroundColor, t),
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      ),
      duration: t < .5 ? a.duration : b.duration,
      curve: t < .5 ? a.curve : b.curve,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperBannerBadgeStyle &&
      bandWidth == other.bandWidth &&
      padding == other.padding &&
      textStyle == other.textStyle &&
      backgroundColor == other.backgroundColor &&
      foregroundColor == other.foregroundColor &&
      borderRadius == other.borderRadius &&
      duration == other.duration &&
      curve == other.curve;
  @override
  int get hashCode => Object.hash(
    bandWidth,
    padding,
    textStyle,
    backgroundColor,
    foregroundColor,
    borderRadius,
    duration,
    curve,
  );
}
