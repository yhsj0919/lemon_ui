import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/core/hyper_theme.dart';
import '../card/hyper_card.dart';
import '../card/hyper_card_theme.dart';
import 'hyper_badge_anchor.dart';
import 'hyper_banner_badge_style.dart';
import 'hyper_banner_badge_theme.dart';

/// A noninteractive diagonal corner ribbon, clipped independently of its child.
///
/// Direct HyperCard children supply their resolved corner radius. For other
/// surfaces specify [borderRadius], otherwise the current card radius is used.
/// Only the four corner positions are supported. The child's shadow is retained.
class HyperBannerBadge extends StatelessWidget {
  const HyperBannerBadge({
    super.key,
    required this.label,
    required this.child,
    this.color,
    this.position = HyperBadgePosition.topRight,
    this.visible = true,
    this.borderRadius,
    this.style,
    this.transitionBuilder,
  });
  final String label;
  final Widget child;
  final Color? color;
  final HyperBadgePosition position;
  final bool visible;
  final BorderRadiusGeometry? borderRadius;
  final HyperBannerBadgeStyle? style;
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  @override
  Widget build(BuildContext context) {
    if (![
      HyperBadgePosition.topLeft,
      HyperBadgePosition.topRight,
      HyperBadgePosition.bottomLeft,
      HyperBadgePosition.bottomRight,
    ].contains(position)) {
      throw ArgumentError.value(position, 'position', '角落横幅仅支持四个角');
    }
    final theme = HyperTheme.of(context);
    final sizes = HyperTheme.sizesOf(context);
    final component = HyperBannerBadgeTheme.of(context).style;
    final baseText = (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
      fontSize: sizes.bannerBadge.textSize,
    );
    final resolved = HyperBannerBadgeStyle(
      bandWidth: sizes.bannerBadge.bandWidth,
      padding: sizes.bannerBadge.padding,
      textStyle: (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
        fontSize: sizes.bannerBadge.textSize,
      ),
      backgroundColor: theme.colors.primary,
      foregroundColor: Colors.white,
      duration: theme.motion.fastDuration,
      curve: theme.motion.fastCurve,
    ).merge(component).merge(style);
    final card = child is HyperCard ? child as HyperCard : null;
    final radius =
        (borderRadius ??
                resolved.borderRadius ??
                card?.style?.borderRadius ??
                HyperCardTheme.of(context).style?.borderRadius ??
                BorderRadius.circular(sizes.card.radius))
            .resolve(Directionality.of(context));
    final text = baseText
        .merge(resolved.textStyle)
        .copyWith(
          color:
              style?.foregroundColor ??
              style?.textStyle?.color ??
              component.foregroundColor ??
              component.textStyle?.color ??
              Colors.white,
        );
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Semantics(
              label: visible && label.isNotEmpty ? label : null,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : resolved.duration!,
                switchInCurve: resolved.curve!,
                switchOutCurve: resolved.curve!,
                transitionBuilder:
                    transitionBuilder ??
                    AnimatedSwitcher.defaultTransitionBuilder,
                child: visible && label.isNotEmpty
                    ? CustomPaint(
                        key: ValueKey((
                          label,
                          color ?? resolved.backgroundColor,
                          position,
                        )),
                        painter: _RibbonPainter(
                          label: label,
                          textStyle: text,
                          color: color ?? resolved.backgroundColor!,
                          radius: radius,
                          bandWidth: resolved.bandWidth!,
                          padding: resolved.padding!,
                          position: position,
                          direction: Directionality.of(context),
                          textScaler: MediaQuery.textScalerOf(context),
                        ),
                        child: const SizedBox.expand(),
                      )
                    : const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter({
    required this.label,
    required this.textStyle,
    required this.color,
    required this.radius,
    required this.bandWidth,
    required this.padding,
    required this.position,
    required this.direction,
    required this.textScaler,
  });
  final String label;
  final TextStyle textStyle;
  final Color color;
  final BorderRadius radius;
  final double bandWidth, padding;
  final HyperBadgePosition position;
  final TextDirection direction;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final text = TextPainter(
      text: TextSpan(text: label, style: textStyle),
      textDirection: direction,
      textScaler: textScaler,
      textAlign: TextAlign.center,
    );
    text.layout(maxWidth: size.shortestSide / math.sqrt2);
    final band = math.max(bandWidth, text.height + padding * 2);
    final extent = (text.width + text.height + band + padding * 2) / math.sqrt2;
    final left =
        position == HyperBadgePosition.topLeft ||
        position == HyperBadgePosition.bottomLeft;
    final bottom =
        position == HyperBadgePosition.bottomLeft ||
        position == HyperBadgePosition.bottomRight;
    Offset point(double x, double y) => Offset(
      left ? extent - x : size.width - extent + x,
      bottom ? size.height - y : y,
    );
    final path = Path()
      ..moveTo(point(0, 0).dx, point(0, 0).dy)
      ..lineTo(point(extent, 0).dx, point(extent, 0).dy)
      ..lineTo(point(extent, extent).dx, point(extent, extent).dy)
      ..close();
    canvas.save();
    canvas.clipRRect(radius.toRRect(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = color);
    final center = point(
      (extent + band / math.sqrt2) / 2,
      (extent - band / math.sqrt2) / 2,
    );
    canvas.translate(center.dx, center.dy);
    canvas.rotate(left != bottom ? -math.pi / 4 : math.pi / 4);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    canvas.restore();
    text.dispose();
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) =>
      label != oldDelegate.label ||
      textStyle != oldDelegate.textStyle ||
      color != oldDelegate.color ||
      radius != oldDelegate.radius ||
      bandWidth != oldDelegate.bandWidth ||
      padding != oldDelegate.padding ||
      position != oldDelegate.position ||
      direction != oldDelegate.direction ||
      textScaler != oldDelegate.textScaler;
}
