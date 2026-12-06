// The one anatomy every "process" row of a turn shares (thinking, tool calls,
// tool groups, the folded turn, slash commands, notices), so they line up on
// the same two columns as the answer text.

import 'package:flutter/material.dart';

import '../../common/bleed.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';

/// 过程行的几何:**左 24 图形列 + 8 间距 + 文字列**,和正文左缘对齐。
///
/// ```
/// |▣ 运行 · flutter test            ◌|   ← 图形贴正文左缘,行尾贴正文右缘
/// |│ (展开的内容从 32 起)            |   ← 细线在图形中线 x=12
/// ```
///
/// 点按高亮向两侧各溢出 [bleed](见 [Bleed]),内容本身不缩进。
abstract final class StreamRow {
  /// 图形列宽(工具图标、思考图形、状态点居中)。
  static const lead = 20.0;

  /// 图形与文字之间。
  static const gap = 7.0;

  /// 文字列的起点;展开内容从这里起。
  static const indent = lead + gap;

  /// 单行最小高度。
  static const minHeight = 28.0;

  /// 点按高亮溢出到正文外的宽度。
  static const bleed = 6.0;

  /// 行标签(动词、摘要):精炼克制 12.5 号。
  static TextStyle? label(BuildContext context) => Theme.of(context).textTheme.bodyMedium?.copyWith(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.05,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
    height: 1.3,
  );

  /// 行内细节(命令、路径、预览):三级色 12 号。
  static TextStyle? detail(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
        fontSize: 12,
        color: DshColors.of(context).textTertiary,
        height: 1.3,
      );
}

/// 过程行（工具调用、折叠轮次）的克制微面容器。
///
/// 嵌套在 [StreamThread] 内时完全去卡片化（无框、无描边、无阴影），
/// 让所有步骤沿同一条竖向时间轴自然流动，彻底消除「框套框」。
class StreamCardShell extends StatelessWidget {
  const StreamCardShell({
    super.key,
    required this.child,
    this.accent,
    this.active = false,
    this.radius = 10.0,
  });

  final Widget child;

  /// 运行中 / 失败 / 思考等语义描边色；null 使用默认细发丝。
  final Color? accent;
  final bool active;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final nested = _InStreamThread.of(context);
    // Inside an expanded execution panel: pure borderless timeline row, zero nested boxes!
    if (nested) return child;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final fill = dark
        ? (active ? const Color(0xFF171B26) : const Color(0xFF131620))
        : (active ? const Color(0xFFF3F5FA) : const Color(0xFFF1F3F8));
    final borderColor = accent != null
        ? accent!.withValues(alpha: active ? (dark ? 0.36 : 0.28) : (dark ? 0.22 : 0.18))
        : (dark ? Colors.white.withValues(alpha: 0.075) : theme.colorScheme.onSurface.withValues(alpha: 0.065));
    return Bleed(
      horizontal: StreamRow.bleed,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(radius)),
            side: BorderSide(color: borderColor, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: StreamRow.bleed, vertical: 1),
          child: child,
        ),
      ),
    );
  }
}

/// 一行过程行的外壳:最小 28 高、上下 3。
class StreamRowFrame extends StatelessWidget {
  const StreamRowFrame({super.key, required this.child, this.onTap, this.onLongPress});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: StreamRow.minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: StreamRow.bleed, vertical: 3),
        child: child,
      ),
    );
    return Bleed(
      horizontal: StreamRow.bleed,
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, customBorder: Squircle.border(8), child: content),
    );
  }
}

/// 图形列的一格:20×20,子组件居中。
class StreamLead extends StatelessWidget {
  const StreamLead({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: StreamRow.lead,
    child: Center(child: child),
  );
}

/// 行尾的展开箭头:收起朝下,展开朝上,和折叠同一条曲线转。
class StreamChevron extends StatelessWidget {
  const StreamChevron({super.key, required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: open ? 0.5 : 0,
    duration: AppMotion.of(context, AppMotion.collapse),
    curve: AppMotion.collapseCurve,
    child: Icon(AppIcons.expand, size: 13, color: DshColors.of(context).textTertiary),
  );
}

/// 展开内容:左边一道细腻轴线在图形列中线上,内容从文字列起。
class StreamThread extends StatelessWidget {
  const StreamThread({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final railColor = color ?? Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.72);
    return CustomPaint(
      painter: _RailPainter(railColor),
      child: Padding(
        padding: const EdgeInsets.only(left: StreamRow.indent),
        child: _InStreamThread(child: child),
      ),
    );
  }
}

/// 标记当前子树已处在折叠过程 ([StreamThread]) 内，避免子行再画冗余卡片壳。
class _InStreamThread extends InheritedWidget {
  const _InStreamThread({required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InStreamThread>() != null;

  @override
  bool updateShouldNotify(_InStreamThread oldWidget) => false;
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 8) return;
    const x = StreamRow.lead / 2;
    canvas.drawLine(
      const Offset(x, 3),
      Offset(x, size.height - 3),
      Paint()
        ..color = color
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RailPainter old) => old.color != color;
}

/// 动词与摘要之间的间隔点(2dp,竖直居中,两边各 4.5)。
class StreamDot extends StatelessWidget {
  const StreamDot({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4.5),
    child: SizedBox.square(
      dimension: 2,
      child: DecoratedBox(
        decoration: BoxDecoration(color: DshColors.of(context).textTertiary.withValues(alpha: 0.6), shape: BoxShape.circle),
      ),
    ),
  );
}
