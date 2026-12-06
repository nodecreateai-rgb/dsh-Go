// Bespoke, compact vector code-language file icons in the studio's satin
// tinted-glass squircle language: Python, JS, TS, Go, Rust, HTML, CSS, Dart,
// Swift, Shell, JSON, YAML, Markdown, SQL, Vue, C/C++, Java, Kotlin, etc.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Visual specification for a recognized programming / markup / config file.
@immutable
class CodeFileSpec {
  const CodeFileSpec({
    required this.kind,
    required this.lightColor,
    required this.darkColor,
    this.secondaryLight,
    this.secondaryDark,
    this.label,
  });

  final CodeFileKind kind;
  final Color lightColor;
  final Color darkColor;
  final Color? secondaryLight;
  final Color? secondaryDark;
  final String? label;

  Color primary(Brightness b) => b == Brightness.dark ? darkColor : lightColor;
  Color? secondary(Brightness b) => b == Brightness.dark ? secondaryDark : secondaryLight;
}

enum CodeFileKind {
  python,
  javascript,
  typescript,
  go,
  rust,
  html,
  css,
  scss,
  dart,
  swift,
  shell,
  json,
  config,
  markdown,
  sql,
  vue,
  svelte,
  docker,
  mono,
}

/// Resolves a filename or path to a [CodeFileSpec], or null for non-code files.
CodeFileSpec? codeFileSpecOf(String nameOrPath) {
  final slash = math.max(nameOrPath.lastIndexOf('/'), nameOrPath.lastIndexOf('\\'));
  final base = (slash >= 0 ? nameOrPath.substring(slash + 1) : nameOrPath).trim();
  if (base.isEmpty) return null;
  final lower = base.toLowerCase();

  if (lower == 'dockerfile' || lower.startsWith('dockerfile.')) {
    return const CodeFileSpec(
      kind: CodeFileKind.docker,
      lightColor: Color(0xFF1B86D6),
      darkColor: Color(0xFF4EB2FF),
    );
  }
  if (lower == 'makefile' || lower == 'gnumakefile') {
    return const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFFC26D1F),
      darkColor: Color(0xFFF09D4A),
      label: 'MK',
    );
  }
  if (lower == 'cargo.toml' || lower == 'cargo.lock') {
    return const CodeFileSpec(
      kind: CodeFileKind.rust,
      lightColor: Color(0xFFC84324),
      darkColor: Color(0xFFF27355),
    );
  }
  if (lower == 'go.mod' || lower == 'go.sum') {
    return const CodeFileSpec(
      kind: CodeFileKind.go,
      lightColor: Color(0xFF0096B8),
      darkColor: Color(0xFF33D1F0),
    );
  }

  final dot = lower.lastIndexOf('.');
  if (dot <= 0 || dot == lower.length - 1) return null;
  final ext = lower.substring(dot + 1);

  return switch (ext) {
    'py' || 'pyw' || 'pyi' || 'ipynb' => const CodeFileSpec(
      kind: CodeFileKind.python,
      lightColor: Color(0xFF3572A5),
      darkColor: Color(0xFF5CA6E6),
      secondaryLight: Color(0xFFE0A419),
      secondaryDark: Color(0xFFF6CE4C),
    ),
    'js' || 'mjs' || 'cjs' || 'jsx' => const CodeFileSpec(
      kind: CodeFileKind.javascript,
      lightColor: Color(0xFFB38000),
      darkColor: Color(0xFFF5D842),
      secondaryLight: Color(0xFFE6AC00),
      secondaryDark: Color(0xFFF5D842),
      label: 'JS',
    ),
    'ts' || 'mts' || 'cts' || 'tsx' => const CodeFileSpec(
      kind: CodeFileKind.typescript,
      lightColor: Color(0xFF2B6EC2),
      darkColor: Color(0xFF60A5FA),
      label: 'TS',
    ),
    'go' => const CodeFileSpec(
      kind: CodeFileKind.go,
      lightColor: Color(0xFF0096B8),
      darkColor: Color(0xFF33D1F0),
    ),
    'rs' => const CodeFileSpec(
      kind: CodeFileKind.rust,
      lightColor: Color(0xFFC84324),
      darkColor: Color(0xFFF27355),
    ),
    'html' || 'htm' || 'xhtml' || 'xml' || 'svg' => const CodeFileSpec(
      kind: CodeFileKind.html,
      lightColor: Color(0xFFD94A26),
      darkColor: Color(0xFFFF724C),
    ),
    'css' => const CodeFileSpec(
      kind: CodeFileKind.css,
      lightColor: Color(0xFF2862E8),
      darkColor: Color(0xFF6696FF),
    ),
    'scss' || 'sass' || 'less' => const CodeFileSpec(
      kind: CodeFileKind.scss,
      lightColor: Color(0xFFC44D85),
      darkColor: Color(0xFFEB7BB0),
    ),
    'dart' => const CodeFileSpec(
      kind: CodeFileKind.dart,
      lightColor: Color(0xFF0175C2),
      darkColor: Color(0xFF42B8FF),
      secondaryLight: Color(0xFF29B6F6),
      secondaryDark: Color(0xFF7DD8FF),
    ),
    'swift' => const CodeFileSpec(
      kind: CodeFileKind.swift,
      lightColor: Color(0xFFE04B30),
      darkColor: Color(0xFFFF7256),
    ),
    'sh' || 'bash' || 'zsh' || 'fish' || 'ps1' || 'bat' || 'cmd' => const CodeFileSpec(
      kind: CodeFileKind.shell,
      lightColor: Color(0xFF1C8E59),
      darkColor: Color(0xFF42D18F),
    ),
    'json' || 'jsonc' || 'jsonl' || 'arb' => const CodeFileSpec(
      kind: CodeFileKind.json,
      lightColor: Color(0xFFA87812),
      darkColor: Color(0xFFE8B94B),
    ),
    'yaml' || 'yml' || 'toml' || 'ini' || 'env' || 'conf' || 'plist' || 'properties' => const CodeFileSpec(
      kind: CodeFileKind.config,
      lightColor: Color(0xFF6E54D6),
      darkColor: Color(0xFFA78BFA),
    ),
    'md' || 'mdx' => const CodeFileSpec(
      kind: CodeFileKind.markdown,
      lightColor: Color(0xFF475569),
      darkColor: Color(0xFF94A3B8),
    ),
    'sql' || 'sqlite' || 'db' => const CodeFileSpec(
      kind: CodeFileKind.sql,
      lightColor: Color(0xFF0E84A1),
      darkColor: Color(0xFF38BDF8),
    ),
    'vue' => const CodeFileSpec(
      kind: CodeFileKind.vue,
      lightColor: Color(0xFF2E9E6B),
      darkColor: Color(0xFF4DD495),
      secondaryLight: Color(0xFF35495E),
      secondaryDark: Color(0xFF94A3B8),
    ),
    'svelte' => const CodeFileSpec(
      kind: CodeFileKind.svelte,
      lightColor: Color(0xFFE63E00),
      darkColor: Color(0xFFFF6D3B),
      label: 'SV',
    ),
    'c' || 'h' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF3964B0),
      darkColor: Color(0xFF70A1F5),
      label: 'C',
    ),
    'cpp' || 'cc' || 'cxx' || 'hpp' || 'hh' || 'mm' || 'm' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF365AA8),
      darkColor: Color(0xFF6E9CF2),
      label: 'C+',
    ),
    'cs' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF6D42B8),
      darkColor: Color(0xFFA77DF5),
      label: 'C#',
    ),
    'java' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFFC85328),
      darkColor: Color(0xFFF07B4F),
      label: 'JV',
    ),
    'kt' || 'kts' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF754CE6),
      darkColor: Color(0xFFA988FF),
      label: 'KT',
    ),
    'rb' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFFC2303D),
      darkColor: Color(0xFFF0606D),
      label: 'RB',
    ),
    'php' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF5D66A8),
      darkColor: Color(0xFF929CE0),
      label: 'PHP',
    ),
    'ets' || 'arkts' => const CodeFileSpec(
      kind: CodeFileKind.mono,
      lightColor: Color(0xFF2873C4),
      darkColor: Color(0xFF60A9F5),
      label: 'ETS',
    ),
    'dockerfile' => const CodeFileSpec(
      kind: CodeFileKind.docker,
      lightColor: Color(0xFF1B86D6),
      darkColor: Color(0xFF4EB2FF),
    ),
    _ => null,
  };
}

/// Satin tinted-glass squircle icon for a recognized code file.
class CodeFileIcon extends StatelessWidget {
  const CodeFileIcon({super.key, required this.spec, this.size = 32, this.radius});

  /// Returns a [CodeFileIcon] when [nameOrPath] matches a known code language,
  /// or null otherwise.
  static Widget? maybe({required String nameOrPath, double size = 32, double? radius}) {
    final spec = codeFileSpecOf(nameOrPath);
    if (spec == null) return null;
    return CodeFileIcon(spec: spec, size: size, radius: radius);
  }

  final CodeFileSpec spec;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final primary = spec.primary(brightness);
    final secondary = spec.secondary(brightness);
    final tintBase = spec.kind == CodeFileKind.javascript ? (secondary ?? primary) : primary;
    final r = radius ?? (size * 0.275).clamp(5.5, 10.0);

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: tintBase.withValues(alpha: dark ? 0.16 : 0.105),
            shape: Squircle.border(
              r,
              side: BorderSide(color: tintBase.withValues(alpha: dark ? 0.30 : 0.22), width: 0.5),
            ),
          ),
          child: Center(
            child: _glyph(primary: primary, secondary: secondary, dark: dark),
          ),
        ),
      ),
    );
  }

  Widget _glyph({required Color primary, Color? secondary, required bool dark}) {
    final glyphSize = size * 0.62;
    return switch (spec.kind) {
      CodeFileKind.python => CustomPaint(
        size: Size.square(glyphSize),
        painter: _PythonPainter(blue: primary, gold: secondary ?? primary, eyeCutout: dark ? const Color(0xFF161A23) : const Color(0xFFF6F8FC)),
      ),
      CodeFileKind.javascript || CodeFileKind.typescript => _CornerBadgeText(
        text: spec.label!,
        color: primary,
        size: size,
      ),
      CodeFileKind.go => CustomPaint(
        size: Size(size * 0.78, size * 0.52),
        painter: _GoPainter(color: primary),
      ),
      CodeFileKind.rust => CustomPaint(
        size: Size.square(size * 0.68),
        painter: _RustPainter(color: primary),
      ),
      CodeFileKind.html => CustomPaint(
        size: Size(size * 0.68, size * 0.56),
        painter: _HtmlPainter(color: primary),
      ),
      CodeFileKind.css || CodeFileKind.scss => CustomPaint(
        size: Size.square(size * 0.56),
        painter: _CssHashPainter(color: primary),
      ),
      CodeFileKind.dart => CustomPaint(
        size: Size.square(glyphSize),
        painter: _DartPainter(primary: primary, accent: secondary ?? primary),
      ),
      CodeFileKind.swift => CustomPaint(
        size: Size.square(glyphSize),
        painter: _SwiftPainter(color: primary),
      ),
      CodeFileKind.shell => CustomPaint(
        size: Size(size * 0.62, size * 0.52),
        painter: _ShellPainter(color: primary),
      ),
      CodeFileKind.json => CustomPaint(
        size: Size(size * 0.60, size * 0.56),
        painter: _BracesPainter(color: primary),
      ),
      CodeFileKind.config => CustomPaint(
        size: Size.square(size * 0.56),
        painter: _ConfigPainter(color: primary),
      ),
      CodeFileKind.markdown => CustomPaint(
        size: Size(size * 0.68, size * 0.50),
        painter: _MarkdownPainter(color: primary),
      ),
      CodeFileKind.sql => CustomPaint(
        size: Size(size * 0.54, size * 0.60),
        painter: _SqlPainter(color: primary),
      ),
      CodeFileKind.vue => CustomPaint(
        size: Size(size * 0.62, size * 0.56),
        painter: _VuePainter(outer: primary, inner: secondary ?? primary),
      ),
      CodeFileKind.docker => CustomPaint(
        size: Size(size * 0.66, size * 0.56),
        painter: _DockerPainter(color: primary),
      ),
      CodeFileKind.svelte || CodeFileKind.mono => _CenterMonoText(
        text: spec.label ?? '',
        color: primary,
        size: size,
      ),
    };
  }
}

/// Iconic JS / TS bold corner-anchored typographic mark.
class _CornerBadgeText extends StatelessWidget {
  const _CornerBadgeText({required this.text, required this.color, required this.size});

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0.32, 0.36),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size * 0.39,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.45,
          height: 1.0,
          color: color,
        ),
      ),
    );
  }
}

/// Clean centered studio monogram for C / C++ / Kotlin / Java / Ruby / PHP / etc.
class _CenterMonoText extends StatelessWidget {
  const _CenterMonoText({required this.text, required this.color, required this.size});

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = text.length >= 3 ? 0.27 : text.length == 2 ? 0.35 : 0.42;
    return Text(
      text,
      maxLines: 1,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: size * scale,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
        height: 1.0,
        color: color,
      ),
    );
  }
}

/// Iconic interlocking blue + gold twin Python emblem.
class _PythonPainter extends CustomPainter {
  const _PythonPainter({required this.blue, required this.gold, required this.eyeCutout});

  final Color blue;
  final Color gold;
  final Color eyeCutout;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = Radius.circular(w * 0.19);
    final gap = w * 0.04;

    final bluePaint = Paint()..color = blue;
    final goldPaint = Paint()..color = gold;
    final eyePaint = Paint()..color = eyeCutout;

    // Upper blue python body: top bar + left shoulder lobe.
    final upper = Path()
      ..addRRect(RRect.fromLTRBR(w * 0.24, 0, w * 0.74, h * 0.48 - gap * 0.5, r))
      ..addRRect(RRect.fromLTRBR(0, h * 0.24, w * 0.48, h * 0.72, r));
    canvas.drawPath(upper, bluePaint);

    // Lower gold python body: bottom bar + right shoulder lobe.
    final lower = Path()
      ..addRRect(RRect.fromLTRBR(w * 0.26, h * 0.52 + gap * 0.5, w * 0.76, h, r))
      ..addRRect(RRect.fromLTRBR(w * 0.52, h * 0.28, w, h * 0.76, r));
    canvas.drawPath(lower, goldPaint);

    // Crisp eye cutouts.
    final eyeR = w * 0.068;
    canvas.drawCircle(Offset(w * 0.38, h * 0.155), eyeR, eyePaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.845), eyeR, eyePaint);
  }

  @override
  bool shouldRepaint(_PythonPainter old) => blue != old.blue || gold != old.gold || eyeCutout != old.eyeCutout;
}

/// Signature Go mark: dynamic speed streaks + crisp geometric "GO".
class _GoPainter extends CustomPainter {
  const _GoPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = (h * 0.11).clamp(1.1, 2.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Speed lines on left.
    canvas.drawLine(Offset(w * 0.04, h * 0.36), Offset(w * 0.19, h * 0.36), stroke);
    canvas.drawLine(Offset(0, h * 0.54), Offset(w * 0.16, h * 0.54), stroke);
    canvas.drawLine(Offset(w * 0.06, h * 0.72), Offset(w * 0.18, h * 0.72), stroke);

    // Bold crisp "GO" slightly italicized.
    final tp = TextPainter(
      text: TextSpan(
        text: 'GO',
        style: TextStyle(
          fontSize: h * 0.74,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -0.5,
          height: 1.0,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.24, (h - tp.height) / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_GoPainter old) => color != old.color;
}

/// Iconic Rust cogwheel ring framing a bold centered "R".
class _RustPainter extends CustomPainter {
  const _RustPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.shortestSide * 0.45;
    final ringR = size.shortestSide * 0.38;
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.095).clamp(1.2, 2.2);

    canvas.drawCircle(Offset(cx, cy), ringR, ringPaint);

    // 8 crisp gear teeth.
    final toothPaint = Paint()
      ..color = color
      ..strokeWidth = (size.shortestSide * 0.11).clamp(1.3, 2.4)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final p1 = Offset(cx + math.cos(a) * (ringR - 0.3), cy + math.sin(a) * (ringR - 0.3));
      final p2 = Offset(cx + math.cos(a) * (outerR + 0.5), cy + math.sin(a) * (outerR + 0.5));
      canvas.drawLine(p1, p2, toothPaint);
    }

    // Centered bold "R".
    final tp = TextPainter(
      text: TextSpan(
        text: 'R',
        style: TextStyle(
          fontSize: size.shortestSide * 0.48,
          fontWeight: FontWeight.w900,
          height: 1.0,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2 + 0.2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_RustPainter old) => color != old.color;
}

/// Crisp HTML `</>` vector emblem.
class _HtmlPainter extends CustomPainter {
  const _HtmlPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.135).clamp(1.4, 2.3)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = Path()
      ..moveTo(w * 0.30, h * 0.22)
      ..lineTo(w * 0.07, h * 0.50)
      ..lineTo(w * 0.30, h * 0.78);
    final right = Path()
      ..moveTo(w * 0.70, h * 0.22)
      ..lineTo(w * 0.93, h * 0.50)
      ..lineTo(w * 0.70, h * 0.78);
    canvas.drawPath(left, p);
    canvas.drawPath(right, p);
    canvas.drawLine(Offset(w * 0.57, h * 0.14), Offset(w * 0.43, h * 0.86), p);
  }

  @override
  bool shouldRepaint(_HtmlPainter old) => color != old.color;
}

/// Stylized slanted `#` CSS emblem.
class _CssHashPainter extends CustomPainter {
  const _CssHashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.145).clamp(1.5, 2.4)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.37, h * 0.12), Offset(w * 0.25, h * 0.88), p);
    canvas.drawLine(Offset(w * 0.75, h * 0.12), Offset(w * 0.63, h * 0.88), p);
    canvas.drawLine(Offset(w * 0.14, h * 0.36), Offset(w * 0.88, h * 0.36), p);
    canvas.drawLine(Offset(w * 0.10, h * 0.66), Offset(w * 0.84, h * 0.66), p);
  }

  @override
  bool shouldRepaint(_CssHashPainter old) => color != old.color;
}

/// Dual-facet Dart diamond-dart vector.
class _DartPainter extends CustomPainter {
  const _DartPainter({required this.primary, required this.accent});

  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = Path()
      ..moveTo(w * 0.22, h * 0.22)
      ..lineTo(w * 0.78, h * 0.12)
      ..lineTo(w * 0.90, h * 0.52)
      ..lineTo(w * 0.52, h * 0.52)
      ..close();
    final bottom = Path()
      ..moveTo(w * 0.22, h * 0.22)
      ..lineTo(w * 0.52, h * 0.52)
      ..lineTo(w * 0.88, h * 0.88)
      ..lineTo(w * 0.42, h * 0.88)
      ..lineTo(w * 0.12, h * 0.58)
      ..close();
    canvas.drawPath(top, Paint()..color = accent);
    canvas.drawPath(bottom, Paint()..color = primary);
  }

  @override
  bool shouldRepaint(_DartPainter old) => primary != old.primary || accent != old.accent;
}

/// Minimalist soaring Swift wing vector.
class _SwiftPainter extends CustomPainter {
  const _SwiftPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path()
      ..moveTo(w * 0.86, h * 0.78)
      ..quadraticBezierTo(w * 0.44, h * 0.88, w * 0.10, h * 0.62)
      ..quadraticBezierTo(w * 0.38, h * 0.68, w * 0.54, h * 0.56)
      ..quadraticBezierTo(w * 0.30, h * 0.42, w * 0.20, h * 0.22)
      ..quadraticBezierTo(w * 0.46, h * 0.38, w * 0.62, h * 0.44)
      ..quadraticBezierTo(w * 0.56, h * 0.24, w * 0.44, h * 0.12)
      ..quadraticBezierTo(w * 0.82, h * 0.28, w * 0.80, h * 0.62)
      ..quadraticBezierTo(w * 0.90, h * 0.70, w * 0.86, h * 0.78)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SwiftPainter old) => color != old.color;
}

/// Crisp `>_` shell/terminal vector.
class _ShellPainter extends CustomPainter {
  const _ShellPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.15).clamp(1.5, 2.4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final chevron = Path()
      ..moveTo(w * 0.12, h * 0.22)
      ..lineTo(w * 0.44, h * 0.50)
      ..lineTo(w * 0.12, h * 0.78);
    canvas.drawPath(chevron, p);
    canvas.drawLine(Offset(w * 0.54, h * 0.78), Offset(w * 0.90, h * 0.78), p);
  }

  @override
  bool shouldRepaint(_ShellPainter old) => color != old.color;
}

/// Crisp `{ }` JSON braces vector.
class _BracesPainter extends CustomPainter {
  const _BracesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.135).clamp(1.4, 2.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = Path()
      ..moveTo(w * 0.36, h * 0.14)
      ..quadraticBezierTo(w * 0.22, h * 0.14, w * 0.22, h * 0.32)
      ..lineTo(w * 0.22, h * 0.40)
      ..quadraticBezierTo(w * 0.22, h * 0.50, w * 0.10, h * 0.50)
      ..quadraticBezierTo(w * 0.22, h * 0.50, w * 0.22, h * 0.60)
      ..lineTo(w * 0.22, h * 0.68)
      ..quadraticBezierTo(w * 0.22, h * 0.86, w * 0.36, h * 0.86);
    final right = Path()
      ..moveTo(w * 0.64, h * 0.14)
      ..quadraticBezierTo(w * 0.78, h * 0.14, w * 0.78, h * 0.32)
      ..lineTo(w * 0.78, h * 0.40)
      ..quadraticBezierTo(w * 0.78, h * 0.50, w * 0.90, h * 0.50)
      ..quadraticBezierTo(w * 0.78, h * 0.50, w * 0.78, h * 0.60)
      ..lineTo(w * 0.78, h * 0.68)
      ..quadraticBezierTo(w * 0.78, h * 0.86, w * 0.64, h * 0.86);
    canvas.drawPath(left, p);
    canvas.drawPath(right, p);
  }

  @override
  bool shouldRepaint(_BracesPainter old) => color != old.color;
}

/// Key-value config bars for YAML / TOML / INI / ENV.
class _ConfigPainter extends CustomPainter {
  const _ConfigPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = (size.shortestSide * 0.135).clamp(1.4, 2.2);
    final dotR = strokeW * 0.62;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    for (final (y, endX) in [(0.22, 0.88), (0.50, 0.74), (0.78, 0.88)]) {
      canvas.drawCircle(Offset(w * 0.16, h * y), dotR, fill);
      canvas.drawLine(Offset(w * 0.36, h * y), Offset(w * endX, h * y), line);
    }
  }

  @override
  bool shouldRepaint(_ConfigPainter old) => color != old.color;
}

/// Classic Markdown `M↓` vector mark.
class _MarkdownPainter extends CustomPainter {
  const _MarkdownPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.145).clamp(1.4, 2.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // M on left.
    final m = Path()
      ..moveTo(w * 0.08, h * 0.82)
      ..lineTo(w * 0.08, h * 0.18)
      ..lineTo(w * 0.31, h * 0.54)
      ..lineTo(w * 0.54, h * 0.18)
      ..lineTo(w * 0.54, h * 0.82);
    canvas.drawPath(m, p);

    // Down-arrow on right.
    canvas.drawLine(Offset(w * 0.80, h * 0.18), Offset(w * 0.80, h * 0.78), p);
    final arrow = Path()
      ..moveTo(w * 0.67, h * 0.60)
      ..lineTo(w * 0.80, h * 0.82)
      ..lineTo(w * 0.93, h * 0.60);
    canvas.drawPath(arrow, p);
  }

  @override
  bool shouldRepaint(_MarkdownPainter old) => color != old.color;
}

/// Clean stacked SQL database cylinder vector.
class _SqlPainter extends CustomPainter {
  const _SqlPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.125).clamp(1.3, 2.0)
      ..strokeCap = StrokeCap.round;

    final topOval = Rect.fromLTWH(w * 0.10, h * 0.08, w * 0.80, h * 0.24);
    canvas.drawOval(topOval, p);
    canvas.drawLine(Offset(w * 0.10, h * 0.20), Offset(w * 0.10, h * 0.78), p);
    canvas.drawLine(Offset(w * 0.90, h * 0.20), Offset(w * 0.90, h * 0.78), p);
    canvas.drawArc(Rect.fromLTWH(w * 0.10, h * 0.38, w * 0.80, h * 0.24), 0, math.pi, false, p);
    canvas.drawArc(Rect.fromLTWH(w * 0.10, h * 0.66, w * 0.80, h * 0.24), 0, math.pi, false, p);
  }

  @override
  bool shouldRepaint(_SqlPainter old) => color != old.color;
}

/// Vue nested double-chevron vector.
class _VuePainter extends CustomPainter {
  const _VuePainter({required this.outer, required this.inner});

  final Color outer;
  final Color inner;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p1 = Path()
      ..moveTo(w * 0.06, h * 0.14)
      ..lineTo(w * 0.34, h * 0.14)
      ..lineTo(w * 0.50, h * 0.44)
      ..lineTo(w * 0.66, h * 0.14)
      ..lineTo(w * 0.94, h * 0.14)
      ..lineTo(w * 0.50, h * 0.90)
      ..close();
    final p2 = Path()
      ..moveTo(w * 0.26, h * 0.14)
      ..lineTo(w * 0.40, h * 0.14)
      ..lineTo(w * 0.50, h * 0.34)
      ..lineTo(w * 0.60, h * 0.14)
      ..lineTo(w * 0.74, h * 0.14)
      ..lineTo(w * 0.50, h * 0.58)
      ..close();
    canvas.drawPath(p1, Paint()..color = outer);
    canvas.drawPath(p2, Paint()..color = inner);
  }

  @override
  bool shouldRepaint(_VuePainter old) => outer != old.outer || inner != old.inner;
}

/// Minimalist stacked container blocks for Dockerfile.
class _DockerPainter extends CustomPainter {
  const _DockerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..color = color;
    final r = Radius.circular(w * 0.07);
    final boxW = w * 0.22;
    final boxH = h * 0.22;
    // Bottom row of 3 containers + top row of 2.
    for (final x in [0.10, 0.39, 0.68]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * x, h * 0.50, boxW, boxH), r), fill);
    }
    for (final x in [0.24, 0.53]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * x, h * 0.20, boxW, boxH), r), fill);
    }
    // Hull line under containers.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.06, h * 0.78, w * 0.88, h * 0.13), r), fill);
  }

  @override
  bool shouldRepaint(_DockerPainter old) => color != old.color;
}
