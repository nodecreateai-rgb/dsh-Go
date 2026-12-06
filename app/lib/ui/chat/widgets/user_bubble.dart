// SPDX-FileCopyrightText: 2026 CikeSeven
// SPDX-License-Identifier: MIT
// See THIRD_PARTY_NOTICES.md.

import 'package:flutter/material.dart';

import '../../../state/composer_quote.dart' show splitQuote;
import '../../common/expand_reveal.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../media/generate_header.dart';
import '../media/media_format.dart' show mediaParamsLine;
import '../mention/mention_chip.dart';
import '../secret_mask.dart';
import 'message_actions.dart';
import 'message_selection.dart';
import 'quote_chip.dart';
import 'theme_role_tag.dart';

/// Visual prominence for a compact action pill under a pending user bubble.
enum PendingActionTone { primary, secondary, muted, danger }

/// One compact action under a pending / queued user message.
typedef PendingAction = ({String label, VoidCallback onTap, PendingActionTone tone});

/// 用户消息:**右对齐的软气泡**,比页面深一档,像"按进去"的。
///
/// 禁配:气泡底上只用主文字 / 次级文字;三级文字(4.32)与主色(4.22)
/// 不过 AA。
///
/// 长按气泡里的字就地选字([MessageSelection])，可直接「编辑后重发」([onEdit])；
/// 选区上的「更多」打开完整菜单。
///
/// 以引用块开头的消息(引用追问),引文画在气泡顶部([BubbleQuote]),
/// 下面是正文;复制、选择文字、编辑拿到的仍是发出去的原文。
///
/// 可识别的凭据(API Key、令牌、私钥、地址里的密码)只在屏幕上遮挡
/// ([SecretText]);复制、选择文字、编辑拿到的都是原文。已发送的消息每段
/// 带眼睛可以显示,乐观气泡只遮挡。
class UserBubble extends StatelessWidget {
  const UserBubble({
    super.key,
    required this.text,
    this.attachments,
    this.pendingLabel,
    this.pendingIcon = AppIcons.queued,
    this.pendingActions = const [],
    this.onEdit,
    this.onQuote,
  });

  final String text;

  /// Images and file cards, shown right-aligned above the bubble (附件不塞进
  /// 气泡里)。
  final Widget? attachments;

  /// 非空 = 乐观气泡(还没被 DSH 回显),显示在气泡下方("发送中" / "排队中")。
  final String? pendingLabel;
  final IconData pendingIcon;

  /// Compact micro-pill actions after the pending label ("立即发送", "改为插话", "撤回").
  final List<PendingAction> pendingActions;

  /// "编辑后重发" in the selection toolbar and the full menu. Optimistic
  /// bubbles leave it out; they have "撤回" instead.
  final VoidCallback? onEdit;

  /// "引用" in the long-press menu (and in 选择文字); null leaves it out.
  final ValueChanged<String>? onQuote;

  /// What the bubble shows: a generation request without its header.
  String get _shown => GenerateHeader.parse(text)?.description ?? text;

  Future<void> _menu(BuildContext context) async {
    final onEdit = this.onEdit;
    final onQuote = this.onQuote;
    final action = await showMessageMenu(
      context,
      // 菜单顶部的预览也是显示,同样遮挡;预览会把 `**` 当粗体删掉,
      // 所以这里用 •。
      text: maskSecrets(_shown, mark: '•'),
      actions: [
        MessageAction.copy,
        MessageAction.selectText,
        if (onQuote != null) MessageAction.quote,
        if (onEdit != null) MessageAction.edit,
      ],
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case MessageAction.copy:
        await copyMessage(context, _shown);
      case MessageAction.selectText:
        await showSelectTextSheet(context, _shown, onQuote: onQuote);
      case MessageAction.edit:
        onEdit?.call();
      case MessageAction.quote:
        // The message's own words: an earlier quote it opened with stays out.
        onQuote?.call(splitQuote(_shown).body);
      case MessageAction.share || MessageAction.readAloud || MessageAction.regenerate || MessageAction.branch:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final surfaces = DshSurfaces.of(context);
    final themeStyle = DshThemeStyle.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bubbleVariant = themeStyle.components.userBubbleStyle;
    final textColor = switch (bubbleVariant) {
      ThemeUserBubbleStyle.accent => scheme.onPrimaryContainer,
      ThemeUserBubbleStyle.minimal => scheme.onSurface,
      ThemeUserBubbleStyle.gradient => scheme.onPrimary,
      _ => surfaces.onUserBubble,
    };
    final style = AppType.chatBody(context, scale: 0.98, height: 1.46, color: textColor);
    // A generation request (generation mode's parameter header on the first
    // line): the description is the bubble, the parameters a small line under
    // the bubble; the header itself is for the host's plugin.
    final generate = GenerateHeader.parse(text);
    final shown = generate?.description ?? text;
    final (:quote, :body) = splitQuote(shown);
    final interactive = pendingLabel == null;
    // Long-press selects in place. `@` references draw as chips; text with a
    // credential stays a plain SecretText.
    Widget content = ReferenceText(quote == null ? shown : body, style: style, interactive: interactive);
    if (quote != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The quote is display too: credentials in it stay masked.
          BubbleQuote(
            maskSecrets(quote, mark: '•'),
            color: themeStyle.pack == null || bubbleVariant == ThemeUserBubbleStyle.gradient ? textColor : null,
          ),
          if (body.isNotEmpty) ...[const SizedBox(height: 6), content],
        ],
      );
    }

    // Signature asymmetric modern chat bubble (Obsidian in light, deep Cobalt in dark).
    final Decoration bubbleDecoration = themeStyle.pack == null
        ? ShapeDecoration(
            color: surfaces.userBubble,
            shape: RoundedSuperellipseBorder(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(17),
                topRight: Radius.circular(17),
                bottomLeft: Radius.circular(17),
                bottomRight: Radius.circular(5),
              ),
              side: BorderSide(
                color: Colors.white.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.10 : 0.08),
                width: 0.5,
              ),
            ),
            shadows: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.24 : 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          )
        : switch (bubbleVariant) {
            ThemeUserBubbleStyle.soft => ShapeDecoration(color: surfaces.userBubble, shape: themeStyle.bubbleShape()),
            ThemeUserBubbleStyle.outlined => ShapeDecoration(
              color: surfaces.userBubble.withValues(alpha: 0.72),
              shape: themeStyle.bubbleShape(
                themeStyle.userBubbleBorder ?? scheme.outlineVariant,
                themeStyle.borderWidth.clamp(0.8, 2.0),
              ),
            ),
            ThemeUserBubbleStyle.accent => ShapeDecoration(
              color: scheme.primaryContainer,
              shape: themeStyle.bubbleShape(),
            ),
            ThemeUserBubbleStyle.minimal => BoxDecoration(
              border: Border(right: BorderSide(color: themeStyle.rule ?? scheme.primary, width: 2.5)),
            ),
            ThemeUserBubbleStyle.gradient => ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary,
                  Oklch.fromColor(scheme.primary).copyWith(h: (Oklch.fromColor(scheme.primary).h + 24) % 360).toColor(),
                ],
              ),
              shape: themeStyle.bubbleShape(),
            ),
          };
    final bubble = Semantics(
      container: true,
      header: true,
      onLongPress: () => _menu(context),
      child: DecoratedBox(
        decoration: bubbleDecoration,
        child: Padding(
          padding: themeStyle.pack == null
              ? const EdgeInsets.symmetric(horizontal: 13, vertical: 8.5)
              : EdgeInsets.symmetric(horizontal: themeStyle.shapes.bubblePadH, vertical: themeStyle.shapes.bubblePadV),
          child: MessageSelection(
            text: _shown,
            onQuote: onQuote,
            onEdit: onEdit,
            onMore: () => _menu(context),
            child: content,
          ),
        ),
      ),
    );

    final roleTag = themeStyle.pack == null ? null : themeRoleTag(context, themeStyle, user: true);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth * (themeStyle.pack == null ? 0.82 : themeStyle.shapes.bubbleMaxWidth);
        // Explicit nodes: the bubble's long-press node must not pull the
        // attachments' labels into one merged node.
        return Semantics(
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ?roleTag,
              if (attachments case final a?)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: pendingLabel == null ? a : Opacity(opacity: 0.86, child: a),
                ),
              if (attachments != null && shown.trim().isNotEmpty) const SizedBox(height: 8),
              if (shown.trim().isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: AnimatedOpacity(
                    opacity: pendingLabel == null ? 1 : 0.86,
                    duration: AppMotion.of(context, AppMotion.quick),
                    child: bubble,
                  ),
                ),
              if (generate case (:final header, description: _))
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: shown.trim().isEmpty && attachments == null ? 0 : GenerateParamsLine.gap,
                      right: GenerateParamsLine.inset,
                    ),
                    child: GenerateParamsLine(header: header),
                  ),
                ),
              _PendingSlot(label: pendingLabel, icon: pendingIcon, actions: pendingActions),
            ],
          ),
        );
      },
    );
  }
}

/// [_PendingMeta] 的位置:回显时(同一行,标签变成 null)这一行和输入条上
/// 的胶囊同一节奏收起,气泡平稳落位,不会"啪"地矮一截。收起途中还画着
/// 最后一次的状态。
class _PendingSlot extends StatefulWidget {
  const _PendingSlot({required this.label, required this.icon, required this.actions});

  final String? label;
  final IconData icon;
  final List<PendingAction> actions;

  @override
  State<_PendingSlot> createState() => _PendingSlotState();
}

class _PendingSlotState extends State<_PendingSlot> {
  late _PendingMeta? _last = _meta();

  _PendingMeta? _meta() => switch (widget.label) {
    final label? => _PendingMeta(label: label, icon: widget.icon, actions: widget.actions),
    null => null,
  };

  @override
  void didUpdateWidget(_PendingSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Echoed: keep the last line (without its buttons) while it folds away.
    _last =
        _meta() ??
        switch (_last) {
          final last? => _PendingMeta(label: last.label, icon: last.icon, actions: const []),
          null => null,
        };
  }

  @override
  Widget build(BuildContext context) => ExpandReveal(
    open: widget.label != null,
    duration: AppMotion.standard,
    curve: AppMotion.std,
    child: Align(alignment: Alignment.centerRight, child: _last ?? const SizedBox.shrink()),
  );
}

/// 乐观气泡下方的状态与精巧微胶囊操作条;放不下时按可用宽度自动换行。
///
/// 无操作时显示轻盈的右对齐状态脚注;有操作时收敛进一颗贴合气泡右沿的
/// 轻描边微胶囊操作台,用色阶区分主操作(立即发送)与次要/撤回操作。
class _PendingMeta extends StatelessWidget {
  const _PendingMeta({required this.label, required this.icon, required this.actions});

  final String label;
  final IconData icon;
  final List<PendingAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final muted = dsh.textTertiary;

    final iconColor = switch (icon) {
      AppIcons.steer => scheme.primary,
      AppIcons.error => dsh.danger,
      AppIcons.paused => dsh.warning,
      _ => muted,
    };

    if (actions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 5, right: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11.5, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(fontSize: 11, color: muted, height: 1.25),
              ),
            ),
          ],
        ),
      );
    }

    final statusStyle = theme.textTheme.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: scheme.onSurfaceVariant,
      height: 1.2,
    );

    Widget pill(PendingAction action) {
      final (Color bg, Color fg, Color rim, FontWeight weight) = switch (action.tone) {
        PendingActionTone.primary => (
          scheme.primary.withValues(alpha: dark ? 0.22 : 0.11),
          scheme.primary,
          scheme.primary.withValues(alpha: dark ? 0.38 : 0.24),
          FontWeight.w600,
        ),
        PendingActionTone.secondary => (
          scheme.onSurface.withValues(alpha: dark ? 0.09 : 0.055),
          scheme.onSurface.withValues(alpha: 0.85),
          scheme.outlineVariant.withValues(alpha: dark ? 0.42 : 0.58),
          FontWeight.w500,
        ),
        PendingActionTone.muted => (
          scheme.onSurface.withValues(alpha: dark ? 0.04 : 0.025),
          scheme.onSurfaceVariant,
          scheme.outlineVariant.withValues(alpha: dark ? 0.36 : 0.52),
          FontWeight.w500,
        ),
        PendingActionTone.danger => (
          dsh.danger.withValues(alpha: dark ? 0.18 : 0.09),
          dsh.danger,
          dsh.danger.withValues(alpha: dark ? 0.36 : 0.24),
          FontWeight.w600,
        ),
      };
      return TextButton(
        onPressed: action.onTap,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size(0, 23),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(7),
            side: BorderSide(color: rim, width: 0.5),
          ),
          textStyle: theme.textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: weight,
            letterSpacing: -0.05,
            height: 1.15,
          ),
        ),
        child: Text(action.label),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: dark ? const Color(0xFF171C27) : const Color(0xFFFFFFFF),
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(11),
            side: BorderSide(
              color: dark ? Colors.white.withValues(alpha: 0.09) : const Color(0xFFDDE2EC),
              width: 0.5,
            ),
          ),
          shadows: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: dark ? 0.24 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 4, 5, 4),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            runSpacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 12, color: iconColor),
                    const SizedBox(width: 4),
                    Flexible(child: Text(label, style: statusStyle)),
                  ],
                ),
              ),
              for (final action in actions) pill(action),
            ],
          ),
        ),
      ),
    );
  }
}

/// 「图像 · 3:4 · 2 张」 under a generation request: the pending line's look
/// (12 icon, small tertiary text), its right end 8 in from the bubble's
/// straight edge.
class GenerateParamsLine extends StatelessWidget {
  const GenerateParamsLine({super.key, required this.header});

  final GenerateHeader header;

  /// Bubble → line.
  static const gap = 4.0;

  /// The bubble's right edge → the line's end.
  static const inset = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = DshColors.of(context).textTertiary;
    final video = header.kind == GenerateKind.video;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(video ? AppIcons.generateVideo : AppIcons.generateImage, size: 12, color: muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            mediaParamsLine(
              video: video,
              aspect: header.aspect,
              count: header.count,
              seconds: header.seconds,
              resolution: header.resolution,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.tabular(theme.textTheme.labelSmall!.copyWith(color: muted)),
          ),
        ),
      ],
    );
  }
}
