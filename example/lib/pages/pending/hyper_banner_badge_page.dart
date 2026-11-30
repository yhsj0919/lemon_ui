import 'package:flutter/material.dart';
import 'package:lemon_ui/lemon_ui.dart';

import '../../gallery/demo_section.dart';

class HyperBannerBadgePage extends StatefulWidget {
  const HyperBannerBadgePage({super.key});
  @override
  State<HyperBannerBadgePage> createState() => _HyperBannerBadgePageState();
}

class _HyperBannerBadgePageState extends State<HyperBannerBadgePage> {
  bool _visible = true;
  @override
  Widget build(BuildContext context) {
    final s = HyperTheme.sizesOf(context);
    return ListView(
      padding: EdgeInsets.all(s.pageHorizontalPadding),
      children: [
        const HyperText('角落横幅 · 未确认。默认继承当前主题；包裹 HyperCard 时沿用卡片圆角。'),
        HyperButton.text(
          label: Text(_visible ? '隐藏横幅' : '显示横幅'),
          onPressed: () => setState(() => _visible = !_visible),
        ),
        DemoSection(
          title: '默认主题 · 四角',
          child: Wrap(
            spacing: s.compactSectionSpacing,
            runSpacing: s.compactSectionSpacing,
            children: [
              for (final position in [
                HyperBadgePosition.topRight,
                HyperBadgePosition.topLeft,
                HyperBadgePosition.bottomRight,
                HyperBadgePosition.bottomLeft,
              ])
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: HyperBannerBadge(
                    label: '状态',
                    visible: _visible,
                    position: position,
                    child: const HyperCard(
                      height: 144,
                      child: HyperText('卡片内容'),
                    ),
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          title: '实例配色覆盖 · 断电',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: HyperBannerBadge(
              label: '断电',
              color: const Color(0xFFFF7D00),
              visible: _visible,
              child: const HyperCard(height: 144, child: HyperText('设备名称')),
            ),
          ),
        ),
      ],
    );
  }
}
