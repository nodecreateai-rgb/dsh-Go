// The two-column feature tiles of the hub pages.

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'pressable.dart';

/// 磁贴网格:默认两列,紧凑 8dp 间距,同行等高。
class TileGrid extends StatelessWidget {
  const TileGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.spacing = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  }) : assert(columns > 0);

  final List<Widget> children;
  final int columns;
  final double spacing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(SizedBox(width: spacing));
        final i = start + c;
        cells.add(Expanded(child: i < children.length ? children[i] : const SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
        ),
      );
    }
    return Padding(
      padding: padding,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

/// 精巧紧凑的横向功能微磁贴 (54dp 高 · 宝石渐变图标方块 + 紧致单行标题与副文)。
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    this.icon,
    this.art,
    required this.title,
    this.subtitle,
    this.tint,
    this.badge,
    this.corner,
    this.onTap,
    this.enabled = true,
  }) : assert(icon != null || art != null);

  final IconData? icon;

  /// A [glyph]-sized graphic in place of the squircle and [icon].
  final Widget? art;
  final String title;
  final String? subtitle;

  /// One of the 8 identity hues (`DshColors.identity`); null follows the accent.
  final int? tint;

  /// Small label (「网页版」 / unread count).
  final String? badge;

  /// A compact corner button (e.g. open-in-web shortcut).
  final Widget? corner;
  final VoidCallback? onTap;
  final bool enabled;

  static const padding = 10.0;
  static const glyph = 32.0;
  static const cornerIcon = 15.0;

  static const _jewelGradients = <(Color, Color)>[
    (Color(0xFF3B82F6), Color(0xFF2563EB)), // Cobalt
    (Color(0xFF10B981), Color(0xFF059669)), // Emerald
    (Color(0xFF8B5CF6), Color(0xFF7C3AED)), // Violet
    (Color(0xFFF97316), Color(0xFFEA580C)), // Amber Orange
    (Color(0xFFEC4899), Color(0xFFDB2777)), // Rose
    (Color(0xFF06B6D4), Color(0xFF0891B2)), // Cyan
    (Color(0xFF6366F1), Color(0xFF4F46E5)), // Indigo
    (Color(0xFF64748B), Color(0xFF475569)), // Slate
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colors = DshColors.of(context);
    final scheme = theme.colorScheme;
    final grad = _jewelGradients[(tint ?? 0) % _jewelGradients.length];

    final leading = SizedBox.square(
      dimension: FeatureCard.glyph,
      child:
          art ??
          DecoratedBox(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [grad.$1, grad.$2],
              ),
              shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(9.5))),
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
    );

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (badge case final badge?) ...[
                      const SizedBox(width: 5),
                      _CornerBadge(badge),
                    ],
                  ],
                ),
                if (subtitle case final subtitle?) ...[
                  const SizedBox(height: 1.5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10.5,
                      color: colors.textTertiary,
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (corner case final corner?) ...[
            const SizedBox(width: 2),
            SizedBox.square(dimension: 26, child: corner),
          ],
        ],
      ),
    );

    const cardRadius = BorderRadius.all(Radius.circular(13));
    return Semantics(
      button: true,
      enabled: enabled,
      child: Pressable(
        enabled: enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.44,
          duration: AppMotion.of(context, AppMotion.quick),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: dark ? const Color(0xFF151923) : const Color(0xFFFFFFFF),
              shape: RoundedSuperellipseBorder(
                borderRadius: cardRadius,
                side: BorderSide(
                  color: dark ? Colors.white.withValues(alpha: 0.08) : scheme.onSurface.withValues(alpha: 0.075),
                  width: 0.5,
                ),
              ),
              shadows: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: dark ? 0.18 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.antiAlias,
              shape: const RoundedSuperellipseBorder(borderRadius: cardRadius),
              child: InkWell(
                onTap: enabled && onTap != null
                    ? () {
                        CardOrigin.remember(context);
                        onTap!();
                      }
                    : null,
                child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 54), child: body),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerBadge extends StatelessWidget {
  const _CornerBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: dark ? Colors.white.withValues(alpha: 0.09) : theme.colorScheme.onSurface.withValues(alpha: 0.065),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1.5),
        child: Text(
          text,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 9.5,
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}
