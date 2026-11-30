# 角落横幅（未确认）

```dart
HyperBannerBadge(
  label: '断电',
  color: const Color(0xFFFF7D00),
  position: HyperBadgePosition.topRight,
  child: card,
)
```

支持 topLeft、topRight、bottomLeft、bottomRight 四角。缎带的内侧为斜边，
文字沿 45° 对角线保持可读方向。圆角只裁切横幅，不裁切 child 和卡片外阴影，
横幅不拦截 child 的点击。空文案或 visible: false 隐藏横幅，保留 child 状态。

直接包裹 HyperCard 时，默认读取卡片实例 Style、局部 CardTheme 和当前端 Card 尺寸圆角。
普通 Widget 或通过 Padding 等包装的卡片无法自动检查内部形状，默认采用同端 Card 圆角；
可通过 borderRadius 或 HyperBannerBadgeStyle.borderRadius 显式指定。
显式横幅圆角优先。角落位置是物理位置，不随 RTL 镜像；文字方向跟随 Directionality。

全局 HyperThemeData.bannerBadgeTheme → 局部 HyperBannerBadgeTheme → 实例 Style
逐字段覆盖；实例 color、borderRadius 最后覆盖。Style 提供最小缎带宽度 bandWidth、
文字留白 padding、文字样式和前景/背景色、裁切圆角、过渡时长与曲线。
transitionBuilder 可替换显示、隐藏和文案切换的默认过渡；系统减少动画时默认过渡立即完成。
横幅是实色状态装饰，不包裹或改变 child 的材质配置。

四端尺寸集中在 sizes.bannerBadge，通过 copyWith 修改 bandWidth、padding、textSize。
旧尺寸构造兼容：未指定 bannerBadge 时，从同端 badge.contentHeight、horizontalPadding、
textSize 推导。它们为 D 级同端语义复用，单位为逻辑像素；不是 HyperOS / HIUI 官方缎带规格。
未取得官方角落缎带的直接规格，因此没有从目标截图的物理像素推算 dp。
本次核对入口：[小米 HIUI](https://xiaomi.github.io/hiui/)、
[HyperOS 官方设计与产品入口](https://hyperos.mi.com/)；未将普通圆点徽标或小部件物理尺寸当作缎带规格。

文字跟随系统 TextScaler（包括非线性缩放），测量实际字形后扩展三角区域；缎带宽度是
最小值，不以固定高度裁切字体。横幅适用于短状态文案，父内容需有足够面积容纳；
极窄内容或过长文案的可见区域仍受父内容边界限制，完整状态文案提供给语义树。

示例及主题编辑器入口：未确认 → 角落横幅，页面 id hyper-banner-badge。
编辑器按文字、缎带布局、表面与裁切组织，像素尺寸保存整数；范围根据预览卡片的
对角线文本矩形计算，不写回组件默认值。支持四端尺寸与亮暗外观独立保存、导入及恢复继承。

参考图为 456×300 像素，缺少实际设备逻辑尺寸、字体与 DPR。复核图使用同画布尺寸、
DPR=1 与本机微软雅黑；其中卡片圆角和阴影为显式测试覆盖，只验证裁切及几何关系，
不表示已精确还原目标截图的字号、圆角或卡片视觉。
