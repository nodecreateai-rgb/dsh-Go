import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../feel/feel.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../diff_page.dart';
import '../turn_summary.dart';
import 'chat_card.dart';
import '../../common/brief_notice.dart';
import '../../common/code_file_icon.dart';

/// 一轮结束时的**改动卡**:改了哪些文件、各自 +/−,是改动详情页的入口。
///
/// ```
/// ┌──────────────────────────────────────┐
/// │ ▤ 改动了 5 个文件              +31 −6 │  ChatCard 标题行
/// │ ▢ login_controller.dart  app/l… +18 −4│  每行 40,行间不画线
/// │ ▢ README.md  新建                  +6 │
/// │ ▢ CHANGELOG.md                  +1 −1 │
/// │ 查看改动            还有 2 个文件  ›  │  ChatCardFooter
/// └──────────────────────────────────────┘
/// ```
///
/// 最多列 [shownCount] 个文件;点文件直接打开那个文件,点底栏从第一个看起。
class ChangeCard extends StatelessWidget {
  const ChangeCard({super.key, required this.files});

  final List<FileChange> files;

  /// 卡片上最多列几个文件。
  static const shownCount = 3;

  void _open(BuildContext context, int index) {
    Navigator.of(context).push(ChangeDiffPage.route(files, initialIndex: index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final added = files.fold(0, (sum, f) => sum + f.added);
    final removed = files.fold(0, (sum, f) => sum + f.removed);
    final shown = files.length <= shownCount ? files : files.sublist(0, shownCount);
    final hidden = files.length - shown.length;

    return ChatCard(
      icon: AppIcons.diff,
      title: l10n.chatChangedFiles(files.length),
      // One file: its row already carries the counts.
      trailing: files.length > 1 ? DiffCounts(added: added, removed: removed) : null,
      children: [
        for (final (i, file) in shown.indexed) _FileRow(file: file, onTap: () => _open(context, i)),
        ChatCardFooter(
          label: l10n.chatViewChanges,
          meta: hidden > 0 ? l10n.chatMoreFiles(hidden) : null,
          semanticsLabel: hidden > 0 ? l10n.chatViewMoreChanges(hidden) : l10n.chatViewChanges,
          onTap: () => _open(context, 0),
        ),
      ],
    );
  }
}

/// 一行一个文件:文件名、目录(弱化、可省略)、+/−。
class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.onTap});

  final FileChange file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final directory = file.directory;
    void copy() => copyPath(context, file.path);

    final Widget leadingIcon =
        CodeFileIcon.maybe(nameOrPath: file.fileName, size: 22, radius: 6.5) ??
        SizedBox.square(
          dimension: 22,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: (file.created ? dsh.success : colors.onSurfaceVariant).withValues(alpha: dark ? 0.14 : 0.09),
              shape: Squircle.border(
                6.5,
                side: BorderSide(
                  color: (file.created ? dsh.success : colors.onSurfaceVariant).withValues(alpha: dark ? 0.26 : 0.18),
                  width: 0.5,
                ),
              ),
            ),
            child: Icon(
              file.created ? AppIcons.fileNew : AppIcons.document,
              size: 13,
              color: file.created ? dsh.success : dsh.textTertiary,
            ),
          ),
        );

    return Semantics(
      button: true,
      label: l10n.chatFileChangeSemantics(file.shownPath, file.added, file.removed),
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: copy,
      child: InkWell(
        onTap: onTap,
        onLongPress: copy,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 35),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                leadingIcon,
                const SizedBox(width: 9),
                // One line: the name, then the directory, which gives way
                // first when the line runs out.
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: file.fileName),
                        if (file.created)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: dsh.success.withValues(alpha: dark ? 0.16 : 0.10),
                                  shape: RoundedSuperellipseBorder(
                                    borderRadius: const BorderRadius.all(Radius.circular(4.5)),
                                    side: BorderSide(
                                      color: dsh.success.withValues(alpha: dark ? 0.30 : 0.22),
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                                  child: Text(
                                    l10n.chatNewFileSuffix.trim(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9.8,
                                      fontWeight: FontWeight.w600,
                                      color: dsh.success,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (directory.isNotEmpty)
                          TextSpan(
                            text: '  $directory',
                            style: AppType.mono(size: 11, height: 1.35, color: dsh.textTertiary),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.2,
                      fontWeight: FontWeight.w500,
                      height: 1.28,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DiffCounts(added: file.added, removed: file.removed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 等宽数字的 `+18 −4`;一侧为 0 时省掉那一侧(两侧都为 0 显示 `+0`)。
class DiffCounts extends StatelessWidget {
  const DiffCounts({super.key, required this.added, required this.removed});

  final int added;
  final int removed;

  @override
  Widget build(BuildContext context) {
    final dsh = DshColors.of(context);
    final mono = AppType.tabular(AppType.mono(size: 11, weight: FontWeight.w600, height: 1.2));
    Widget chip(String text, Color color) => DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        child: Text(text, style: mono.copyWith(color: color)),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (added > 0 || removed == 0) chip('+$added', dsh.success),
        if ((added > 0 || removed == 0) && removed > 0) const SizedBox(width: 4),
        if (removed > 0) chip('−$removed', dsh.danger),
      ],
    );
  }
}

/// 复制完整路径并给一句轻提示。
Future<void> copyPath(BuildContext context, String path) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  await Clipboard.setData(ClipboardData(text: path));
  Feel.tick();
  messenger?.showBriefNotice(l10n.chatPathCopied);
}
