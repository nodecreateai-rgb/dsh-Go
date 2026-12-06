import 'package:flutter/material.dart';

/// How long a one-line confirmation (「已复制」「已保存」) stays up, enter and
/// exit animation not counted. Longer text gets a little more, up to
/// [kBriefNoticeMaxDuration], so a saved-to path can still be read.
///
/// Plain SnackBars and notices with an action keep the SnackBar defaults: an action
/// stays until it is used (Flutter's `persist`), the rest four seconds. An
/// undo notice ([BriefNotice.showUndoNotice]) lasts exactly its window.
const kBriefNoticeDuration = Duration(milliseconds: 1000);

/// The ceiling for [briefNoticeDuration].
const kBriefNoticeMaxDuration = Duration(milliseconds: 2000);

/// [kBriefNoticeDuration] for [text], stretched by its length: a Chinese
/// character counts double a Latin letter.
Duration briefNoticeDuration(String text) {
  var units = 0;
  for (final rune in text.runes) {
    units += rune >= 0x2E80 ? 2 : 1;
  }
  final ms = (700 + units * 30).clamp(kBriefNoticeDuration.inMilliseconds, kBriefNoticeMaxDuration.inMilliseconds);
  return Duration(milliseconds: ms);
}

/// A petite floating micro-pill confirmation: centered Dynamic-Island style,
/// tap anywhere on it to dismiss immediately.
SnackBar briefNoticeBar(String text, {EdgeInsetsGeometry? margin}) => SnackBar(
  backgroundColor: Colors.transparent,
  elevation: 0,
  padding: EdgeInsets.zero,
  duration: briefNoticeDuration(text),
  margin: margin ?? const EdgeInsets.fromLTRB(20, 0, 20, 18),
  content: Builder(
    builder: (context) {
      final theme = Theme.of(context);
      final dark = theme.brightness == Brightness.dark;
      final bg = dark ? const Color(0xFFF2F4F8) : const Color(0xFF151822);
      final fg = dark ? const Color(0xFF111318) : const Color(0xFFFFFFFF);
      return Center(
        heightFactor: 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ScaffoldMessenger.of(context).removeCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: bg,
              shape: StadiumBorder(
                side: BorderSide(
                  color: dark ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.28 : 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                  color: fg,
                ),
              ),
            ),
          ),
        ),
      );
    },
  ),
);

extension BriefNotice on ScaffoldMessengerState {
  /// Shows [text] as a brief confirmation, taking the place of whatever is
  /// up: tapping 复制 twice doesn't queue two.
  void showBriefNotice(String text) {
    removeCurrentSnackBar();
    showSnackBar(briefNoticeBar(text));
  }

  /// [text] with 撤销 for exactly [window], put up at once in place of
  /// anything shown or queued, so the notice and the undo window end
  /// together.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndoNotice(
    String text, {
    required String undoLabel,
    required VoidCallback onUndo,
    required Duration window,
  }) {
    clearSnackBars();
    removeCurrentSnackBar();
    return showSnackBar(
      SnackBar(
        content: Text(text),
        duration: window,
        persist: false,
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      ),
    );
  }
}

/// [BriefNotice.showBriefNotice] on [context]'s messenger, if there is one.
void showBriefNotice(BuildContext context, String text) => ScaffoldMessenger.maybeOf(context)?.showBriefNotice(text);
