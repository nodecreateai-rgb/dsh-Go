// The regrouped hub, measured: every card 16 from both screen edges, every
// group's icon discs in one column 16 inside the cards, titles in one column,
// group headings on the 24 line, rows 52 tall, the search capsule over the
// overview card on the same edges; a group's discs share its hue.

import 'package:dsh_app/l10n/l10n.dart';
import 'package:dsh_app/runtime/runtime_state.dart';
import 'package:dsh_app/state/hosts_state.dart';
import 'package:dsh_app/state/plugins_state.dart';
import 'package:dsh_app/state/settings_state.dart';
import 'package:dsh_client/dsh_client.dart' show PluginBundle;
import 'package:dsh_app/ui/common/search_capsule.dart';
import 'package:dsh_app/ui/settings/settings_screen.dart';
import 'package:dsh_app/ui/settings/settings_widgets.dart';
import 'package:dsh_app/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../phone/support.dart' show FixedActiveHost, FixedHosts;
import '../shell/golden_harness.dart';

const _tol = 0.6;
const _width = 390.0;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('six groups on one grid', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(_width * 2, 2600 * 2);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      goldenApp(
        home: const SettingsScreen(),
        brightness: Brightness.light,
        overrides: [
          activeHostProvider.overrideWith(() => FixedActiveHost(HostRef.local)),
          hostsProvider.overrideWith(FixedHosts.new),
          localRuntimeProvider.overrideWith(
            () => FakeRuntime(const LocalRuntimeState(loaded: true, status: runningStatus)),
          ),
          settingsProvider.overrideWith(() => FakeSettings(const AppSettings(loaded: true))),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final sections = tester.widgetList<SettingsSection>(find.byType(SettingsSection)).toList();
    expect([for (final s in sections) s.title], ['外观', '能力', '通用', '主机', '帮助与关于']);

    // Top 2×2 core Bento cards sit on the same 16dp page gutters.
    for (final title in ['模型', '权限', '手机操控', '主题']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }

    final capsule = tester.getRect(find.byType(SearchCapsuleButton));
    for (final section in find.byType(SettingsSection).evaluate()) {
      final card = tester.getRect(
        find.descendant(of: find.byWidget(section.widget), matching: find.byType(GlassSurface)).first,
      );
      expect(card.left, moreOrLessEquals(16, epsilon: _tol));
      expect(_width - card.right, moreOrLessEquals(16, epsilon: _tol));
      expect(card.left, moreOrLessEquals(capsule.left, epsilon: _tol));
      expect(card.right, moreOrLessEquals(capsule.right, epsilon: _tol));
      final heading = (section.widget as SettingsSection).title!;
      expect(tester.getRect(find.text(heading)).left, moreOrLessEquals(24, epsilon: _tol), reason: heading);

      // One hue per group.
      final discs = tester.widgetList<SettingsIcon>(
        find.descendant(of: find.byWidget(section.widget), matching: find.byType(SettingsIcon)),
      );
      expect({for (final d in discs) d.tint}.length, 1, reason: heading);
    }

    // Every SettingsTile icon in one column, 16 in; every title in one column.
    for (final tile in tester.widgetList<SettingsTile>(find.byType(SettingsTile))) {
      final title = tile.title ?? tile.spot!.title(appL10n);
      final row = find.ancestor(of: find.text(title), matching: find.byType(ConstrainedBox)).first;
      expect(tester.getSize(row).height, SettingsMetrics.rowHeight, reason: title);
      expect(
        tester.getRect(find.text(title)).left,
        moreOrLessEquals(16 + SettingsMetrics.textStart, epsilon: _tol),
        reason: title,
      );
    }
  });

  testWidgets('plugins count only includes user-installed bundles (#2920)', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(_width * 2, 2600 * 2);
    addTearDown(tester.view.reset);
    final bundles = [
      const PluginBundle(name: 'user-plugin-a', installed: true, enabled: true, official: false),
      const PluginBundle(name: 'user-plugin-b', installed: true, enabled: false, official: false),
      const PluginBundle(name: 'dsh-base', installed: false, enabled: true, official: true),
      const PluginBundle(name: 'official-opt', installed: true, enabled: true, official: true, optional: true),
      const PluginBundle(name: 'official-ondemand', installed: false, enabled: false, official: true, availability: 'on-demand'),
    ];
    await tester.pumpWidget(
      goldenApp(
        home: const SettingsScreen(),
        brightness: Brightness.light,
        overrides: [
          activeHostProvider.overrideWith(() => FixedActiveHost(HostRef.local)),
          hostsProvider.overrideWith(FixedHosts.new),
          localRuntimeProvider.overrideWith(
            () => FakeRuntime(const LocalRuntimeState(loaded: true, status: runningStatus)),
          ),
          settingsProvider.overrideWith(() => FakeSettings(const AppSettings(loaded: true))),
          installedPluginsProvider.overrideWith(() => _FixedInstalledPlugins(bundles)),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(appL10n.hubValuePlugins(2)), findsOneWidget);
    expect(find.text(appL10n.hubValuePlugins(5)), findsNothing);
  });
}

class _FixedInstalledPlugins extends InstalledPluginsController {
  _FixedInstalledPlugins(this._bundles);
  final List<PluginBundle> _bundles;

  @override
  Future<List<PluginBundle>?> build() async => _bundles;
}
