import 'package:dsh_app/ui/common/code_file_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognizes core programming, markup, and config filenames', () {
    expect(codeFileSpecOf('sorting_algorithms.py')?.kind, CodeFileKind.python);
    expect(codeFileSpecOf('app.js')?.kind, CodeFileKind.javascript);
    expect(codeFileSpecOf('index.tsx')?.kind, CodeFileKind.typescript);
    expect(codeFileSpecOf('main.go')?.kind, CodeFileKind.go);
    expect(codeFileSpecOf('go.mod')?.kind, CodeFileKind.go);
    expect(codeFileSpecOf('lib.rs')?.kind, CodeFileKind.rust);
    expect(codeFileSpecOf('Cargo.toml')?.kind, CodeFileKind.rust);
    expect(codeFileSpecOf('index.html')?.kind, CodeFileKind.html);
    expect(codeFileSpecOf('styles.css')?.kind, CodeFileKind.css);
    expect(codeFileSpecOf('theme.scss')?.kind, CodeFileKind.scss);
    expect(codeFileSpecOf('main.dart')?.kind, CodeFileKind.dart);
    expect(codeFileSpecOf('Runner.swift')?.kind, CodeFileKind.swift);
    expect(codeFileSpecOf('deploy.sh')?.kind, CodeFileKind.shell);
    expect(codeFileSpecOf('package.json')?.kind, CodeFileKind.json);
    expect(codeFileSpecOf('pubspec.yaml')?.kind, CodeFileKind.config);
    expect(codeFileSpecOf('README.md')?.kind, CodeFileKind.markdown);
    expect(codeFileSpecOf('schema.sql')?.kind, CodeFileKind.sql);
    expect(codeFileSpecOf('App.vue')?.kind, CodeFileKind.vue);
    expect(codeFileSpecOf('Dockerfile')?.kind, CodeFileKind.docker);
    expect(codeFileSpecOf('Makefile')?.label, 'MK');
    expect(codeFileSpecOf('report.pdf'), isNull);
    expect(codeFileSpecOf('photo.png'), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('renders all code file icons cleanly (${brightness.name})', (tester) async {
      const files = [
        'a.py',
        'a.js',
        'a.ts',
        'a.go',
        'a.rs',
        'a.html',
        'a.css',
        'a.scss',
        'a.dart',
        'a.swift',
        'a.sh',
        'a.json',
        'a.yaml',
        'a.md',
        'a.sql',
        'a.vue',
        'Dockerfile',
        'a.cpp',
        'a.java',
        'a.kt',
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Scaffold(
            body: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in files) CodeFileIcon.maybe(nameOrPath: name, size: 32)!,
                for (final name in files) CodeFileIcon.maybe(nameOrPath: name, size: 22)!,
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(CodeFileIcon), findsNWidgets(files.length * 2));
    });
  }
}
