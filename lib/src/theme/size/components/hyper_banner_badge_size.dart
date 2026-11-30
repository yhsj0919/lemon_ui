import 'package:flutter/foundation.dart';

/// Ribbon minimum thickness, text padding and font size in logical pixels.
@immutable
final class HyperBannerBadgeSize {
  const HyperBannerBadgeSize({
    required this.bandWidth,
    required this.padding,
    required this.textSize,
  }) : assert(bandWidth >= 0),
       assert(padding >= 0),
       assert(textSize > 0);
  final double bandWidth, padding, textSize;
  HyperBannerBadgeSize copyWith({
    double? bandWidth,
    double? padding,
    double? textSize,
  }) => HyperBannerBadgeSize(
    bandWidth: bandWidth ?? this.bandWidth,
    padding: padding ?? this.padding,
    textSize: textSize ?? this.textSize,
  );
  static HyperBannerBadgeSize lerp(
    HyperBannerBadgeSize a,
    HyperBannerBadgeSize b,
    double t,
  ) => HyperBannerBadgeSize(
    bandWidth: a.bandWidth + (b.bandWidth - a.bandWidth) * t,
    padding: a.padding + (b.padding - a.padding) * t,
    textSize: a.textSize + (b.textSize - a.textSize) * t,
  );
  @override
  bool operator ==(Object other) =>
      other is HyperBannerBadgeSize &&
      other.bandWidth == bandWidth &&
      other.padding == padding &&
      other.textSize == textSize;
  @override
  int get hashCode => Object.hash(bandWidth, padding, textSize);
}
