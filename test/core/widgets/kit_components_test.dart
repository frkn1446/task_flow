import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/icons/svg_path.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/gallery/kit_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../../support/kit_harness.dart';

void main() {
  group('icons', () {
    test('every icon shape is valid and has a unique name', () {
      final names = AppIcons.all.map((i) => i.name).toSet();
      expect(names, hasLength(AppIcons.all.length));
      for (final icon in AppIcons.all) {
        expect(icon.shapes, isNotEmpty, reason: icon.name);
        for (final shape in icon.shapes) {
          if (shape is PathShape) {
            final bounds = parseSvgPath(shape.data).getBounds();
            // getBounds includes bezier control points: allow some slack.
            expect(bounds.left, greaterThanOrEqualTo(-1.5), reason: icon.name);
            expect(bounds.top, greaterThanOrEqualTo(-1.5), reason: icon.name);
            expect(bounds.right, lessThanOrEqualTo(25.5), reason: icon.name);
            expect(bounds.bottom, lessThanOrEqualTo(25.5), reason: icon.name);
          }
        }
      }
    });

    test('svg path parser: commands and errors', () {
      expect(
        parseSvgPath('M1 2L3 4').getBounds(),
        const Rect.fromLTRB(1, 2, 3, 4),
      );
      expect(
        parseSvgPath('m1 2l2 2').getBounds(),
        const Rect.fromLTRB(1, 2, 3, 4),
      );
      expect(
        parseSvgPath('M0 0H5V5h-5z').getBounds(),
        const Rect.fromLTRB(0, 0, 5, 5),
      );
      expect(
        parseSvgPath('M0 0 3 3').getBounds(),
        const Rect.fromLTRB(0, 0, 3, 3),
      );
      expect(
        parseSvgPath('M0 0C1 0 2 1 3 3S5 4 6 6').getBounds().right,
        closeTo(6, 0.01),
      );
      expect(
        parseSvgPath('M4 12a8 8 0 1 1 16 0').getBounds().width,
        closeTo(16, 0.1),
      );
      expect(
        parseSvgPath('M0 0c1 1 2 2 3 3s1 1 2 2').getBounds().right,
        closeTo(5, 0.1),
      );
      expect(() => parseSvgPath('M0 0Q1 1 2 2'), throwsFormatException);
      expect(() => parseSvgPath('M0'), throwsFormatException);
    });

    testWidgets('AppIcon paints, and is announced only with a label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        sadeLight,
        Column(
          children: [
            for (final icon in AppIcons.all) AppIcon(icon, size: 24),
            const AppIcon(AppIcons.check, semanticLabel: 'Tamam işareti'),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Tamam işareti'), findsOneWidget);
      handle.dispose();
    });
  });

  group('every component renders in every theme (1.0x and 1.5x)', () {
    for (final (name, tokens) in allVariants) {
      for (final scale in [1.0, 1.5]) {
        testWidgets('$name at ${scale}x', (tester) async {
          await pumpKit(
            tester,
            tokens,
            const KitSheet(),
            textScale: scale,
            height: 900,
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(KitSheet), findsOneWidget);
          expect(find.byType(TaskRow), findsWidgets);
          expect(find.byType(TimerCard), findsOneWidget);
          expect(find.byType(BudgetMeter), findsOneWidget);
        });
      }
    }
  });

  group('every tappable is at least 44 dp (DESIGN §6 rule 6)', () {
    for (final (name, tokens) in allVariants) {
      testWidgets(name, (tester) async {
        await pumpKit(tester, tokens, const KitSheet(), height: 900);
        final tappables = find.byType(Tappable);
        expect(tappables, findsWidgets);
        for (final element in tappables.evaluate()) {
          final widget = element.widget as Tappable;
          final size = tester.getSize(find.byWidget(widget).first);
          final min = widget.minSize ?? 44;
          expect(
            size.width >= min - 0.5 && size.height >= min - 0.5,
            isTrue,
            reason: '$name: $size for ${widget.semanticLabel}',
          );
        }
      });
    }
  });

  group('TaskRow', () {
    testWidgets('tick, start and tap are wired (Sade)', (tester) async {
      var toggled = 0;
      var started = 0;
      var tapped = 0;
      await pumpKit(
        tester,
        sadeLight,
        TaskRow(
          title: 'Rapor yaz',
          duration: '25 dk',
          priority: TaskPriority.high,
          onToggle: () => toggled++,
          onStart: () => started++,
          onTap: () => tapped++,
        ),
      );
      expect(find.text('Rapor yaz'), findsOneWidget);
      // Sade: duration and priority share the second line.
      expect(find.text('25 dk · Yüksek'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Rapor yaz').first);
      await tester.tap(find.bySemanticsLabel('Başlat'));
      await tester.tap(find.text('Rapor yaz'));
      expect(toggled, 1);
      expect(started, 1);
      expect(tapped, 1);
    });

    testWidgets('done and skipped are struck through and quiet', (
      tester,
    ) async {
      await pumpKit(
        tester,
        sadeLight,
        const Column(
          children: [
            TaskRow(title: 'Bitti', state: TaskRowState.done),
            TaskRow(title: 'Atla', state: TaskRowState.skipped),
          ],
        ),
      );
      for (final label in ['Bitti', 'Atla']) {
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(style.decoration, TextDecoration.lineThrough);
        expect(style.color, sadeLight.colors.textFaint);
      }
    });

    testWidgets('queued steps are faded text without a check', (tester) async {
      await pumpKit(
        tester,
        sadeLight,
        const TaskRow(title: 'Sonraki adım', state: TaskRowState.queued),
      );
      expect(find.byType(AppCheck), findsNothing);
      expect(
        tester.widget<Text>(find.text('Sonraki adım')).style!.color,
        sadeLight.colors.textGhost,
      );
    });

    testWidgets('running is accented and offers pause', (tester) async {
      await pumpKit(
        tester,
        sadeLight,
        TaskRow(title: 'Çalışan', state: TaskRowState.running, onStart: () {}),
      );
      expect(
        tester.widget<Text>(find.text('Çalışan')).style!.color,
        sadeLight.colors.accentText,
      );
      expect(find.bySemanticsLabel('Duraklat'), findsOneWidget);
    });

    testWidgets('waiting and skipped show their status in the meta line', (
      tester,
    ) async {
      await pumpKit(
        tester,
        sadeLight,
        const Column(
          children: [
            TaskRow(title: 'A', state: TaskRowState.waiting, duration: '5 dk'),
            TaskRow(title: 'B', state: TaskRowState.skipped),
          ],
        ),
      );
      expect(find.text('5 dk · Beklemede'), findsOneWidget);
      expect(find.text('Atlandı'), findsOneWidget);
    });

    testWidgets('Gece shows task ids and priority bars', (tester) async {
      await pumpKit(
        tester,
        geceDark,
        const TaskRow(
          title: 'Yaz',
          taskId: 'TEZ-12',
          duration: '25 dk',
          priority: TaskPriority.medium,
        ),
      );
      expect(find.text('TEZ-12'), findsOneWidget);
      expect(find.text('25 dk'), findsOneWidget);
      expect(find.bySemanticsLabel('Orta'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('TEZ-12')).style!.fontFamily,
        'JetBrains Mono',
      );
    });

    testWidgets('Belge shows priority as a tag and uses a square check', (
      tester,
    ) async {
      await pumpKit(
        tester,
        belgeLight,
        const TaskRow(
          title: 'Yaz',
          duration: '25 dk',
          priority: TaskPriority.high,
        ),
      );
      expect(find.byType(AppChip), findsOneWidget);
      expect(find.text('Yüksek'), findsOneWidget);
      expect(tester.getSize(find.byType(AppCheck)), const Size(16, 16));
    });

    testWidgets('Akış shows time, range and a capsule that grows with time', (
      tester,
    ) async {
      await pumpKit(
        tester,
        akisLight,
        const Column(
          children: [
            TaskRow(
              title: 'Kısa',
              timeLabel: '10:00',
              rangeLabel: '10:00 – 10:15',
              capsuleMinutes: 15,
            ),
            TaskRow(title: 'Uzun', timeLabel: '11:00', capsuleMinutes: 90),
            TaskRow(
              title: 'Bitti',
              state: TaskRowState.done,
              timeLabel: '09:00',
              capsuleMinutes: 20,
            ),
          ],
        ),
      );
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('10:00 – 10:15'), findsOneWidget);
      double capsuleHeight(String title) {
        final row = find.ancestor(
          of: find.text(title),
          matching: find.byType(TaskRow),
        );
        final capsule = find.descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (w) => w is Container && (w.constraints?.maxWidth == 30),
          ),
        );
        return tester.getSize(capsule.first).height;
      }

      expect(capsuleHeight('Uzun'), greaterThan(capsuleHeight('Kısa')));
      expect(find.byType(AppIcon), findsWidgets); // tick in the done capsule
    });

    testWidgets('Pastel rows are cards', (tester) async {
      await pumpKit(
        tester,
        pastelLight,
        const TaskRow(title: 'Kart', duration: '10 dk'),
      );
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(TaskRow),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (box.decoration! as BoxDecoration).color,
        pastelLight.colors.surface,
      );
    });

    testWidgets('priorityLabel covers every priority', (tester) async {
      await pumpKit(tester, sadeLight, const SizedBox());
      final l10n = AppLocalizations.of(tester.element(find.byType(SizedBox)));
      expect(priorityLabel(l10n, TaskPriority.none), '');
      expect(priorityLabel(l10n, TaskPriority.low), 'Düşük');
      expect(priorityLabel(l10n, TaskPriority.medium), 'Orta');
      expect(priorityLabel(l10n, TaskPriority.high), 'Yüksek');
    });
  });

  group('buttons, chips, checks and switches', () {
    testWidgets('AppButton kinds, sizes and disabled state', (tester) async {
      var pressed = 0;
      await pumpKit(
        tester,
        sadeLight,
        Column(
          children: [
            AppButton(label: 'Ana', onPressed: () => pressed++),
            AppButton(
              label: 'Küçük',
              onPressed: () => pressed++,
              kind: ButtonKind.soft,
              small: true,
              icon: AppIcons.sparkle,
            ),
            const AppButton(label: 'Kapalı', onPressed: null),
            AppButton(
              label: 'Sil',
              onPressed: () => pressed++,
              kind: ButtonKind.danger,
              expand: true,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Ana'));
      await tester.tap(find.text('Küçük'));
      await tester.tap(find.text('Kapalı'));
      await tester.tap(find.text('Sil'));
      expect(pressed, 3);
      expect(tester.getSize(find.text('Sil')).width, lessThan(400));
      final danger = tester.widget<Text>(find.text('Sil')).style!.color;
      expect(danger, sadeLight.colors.onDanger);
    });

    testWidgets('button shape follows the theme', (tester) async {
      double radius(ThemeTokens t) {
        final box = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(AppButton),
                matching: find.byType(Container),
              ),
            )
            .first;
        return ((box.decoration! as BoxDecoration).borderRadius!
                as BorderRadius)
            .topLeft
            .x;
      }

      await pumpKit(tester, sadeLight, AppButton(label: 'x', onPressed: () {}));
      expect(radius(sadeLight), 19); // pill: half of 38
      await pumpKit(
        tester,
        belgeLight,
        AppButton(label: 'x', onPressed: () {}),
      );
      expect(radius(belgeLight), 6);
      await pumpKit(
        tester,
        pastelLight,
        AppButton(label: 'x', onPressed: () {}),
      );
      expect(radius(pastelLight), 16);
    });

    testWidgets('AppIconButton styles', (tester) async {
      var pressed = 0;
      await pumpKit(
        tester,
        geceDark,
        Row(
          children: [
            for (final style in IconButtonStyle.values)
              AppIconButton(
                icon: AppIcons.play,
                onPressed: () => pressed++,
                semanticLabel: style.name,
                style: style,
              ),
          ],
        ),
      );
      for (final style in IconButtonStyle.values) {
        await tester.tap(find.bySemanticsLabel(style.name));
      }
      expect(pressed, 3);
    });

    testWidgets('AppChip variants and tap', (tester) async {
      var tapped = 0;
      await pumpKit(
        tester,
        belgeLight,
        Wrap(
          children: [
            const AppChip('Nötr'),
            const AppChip('Ton', tonalIndex: 2),
            const AppChip('Vurgu', accent: true),
            AppChip('Dokun', onTap: () => tapped++),
          ],
        ),
      );
      await tester.tap(find.text('Dokun'));
      expect(tapped, 1);
      final tone = tester.widget<Text>(find.text('Ton')).style!.color;
      expect(tone, belgeLight.colors.tonals[2].text);
      final accent = tester.widget<Text>(find.text('Vurgu')).style!.color;
      expect(accent, belgeLight.colors.onAccentStrong);
    });

    testWidgets('AppCheck states in circle and square themes', (tester) async {
      for (final tokens in [sadeLight, belgeLight]) {
        await pumpKit(
          tester,
          tokens,
          Row(children: [for (final s in CheckState.values) AppCheck(s)]),
        );
        expect(find.byType(AppCheck), findsNWidgets(CheckState.values.length));
        expect(tester.takeException(), isNull);
      }
      await pumpKit(
        tester,
        sadeLight,
        const AppCheck(CheckState.done, size: 40),
      );
      expect(tester.getSize(find.byType(AppCheck)), const Size(40, 40));
    });

    testWidgets('AppSwitch toggles and reports state', (tester) async {
      var value = false;
      late StateSetter set;
      await pumpKit(
        tester,
        sadeLight,
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return AppSwitch(
              value: value,
              onChanged: (v) => set(() => value = v),
              semanticLabel: 'Sesli',
            );
          },
        ),
      );
      await tester.tap(find.bySemanticsLabel('Sesli'));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      await pumpKit(
        tester,
        sadeLight,
        const AppSwitch(value: true, onChanged: null, semanticLabel: 'x'),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('AddFab differs by theme and fires', (tester) async {
      var pressed = 0;
      await pumpKit(
        tester,
        sadeLight,
        AddFab(onPressed: () => pressed++, label: 'Ekle'),
      );
      expect(tester.getSize(find.byType(AddFab)).width, 56);
      await tester.tap(find.bySemanticsLabel('Ekle'));
      expect(pressed, 1);
      await pumpKit(
        tester,
        belgeLight,
        AddFab(onPressed: () {}, label: 'Ekle'),
      );
      expect(tester.getSize(find.byType(AddFab)).width, 52);
    });
  });

  group('headers', () {
    testWidgets('SectionHeader in each layout', (tester) async {
      for (final (tokens, expected) in [
        (sadeLight, 'RUTİNLER'),
        (belgeLight, 'Rutinler'),
        (geceDark, 'Rutinler'),
        (akisLight, 'Rutinler'),
        (pastelLight, 'Rutinler'),
      ]) {
        await pumpKit(
          tester,
          tokens,
          const SectionHeader('Rutinler', count: '2 / 3', trailing: Text('+')),
        );
        expect(find.text(expected), findsOneWidget);
        expect(find.text('2 / 3'), findsOneWidget);
        expect(find.text('+'), findsOneWidget);
      }
    });

    testWidgets('ProjectHeader: dot, collapsible, compact and card', (
      tester,
    ) async {
      var taps = 0;
      for (final tokens in [sadeLight, belgeLight, geceDark, pastelLight]) {
        await pumpKit(
          tester,
          tokens,
          ProjectHeader(
            name: 'Tez',
            meta: '3 / 10 sayfa',
            trailing: '12 gün',
            tags: const [ProjectTag('12 gün', 1)],
            progress: 0.3,
            onTap: () => taps++,
          ),
        );
        expect(find.text('Tez'), findsOneWidget);
        await tester.tap(find.text('Tez'));
      }
      expect(taps, 4);
    });

    testWidgets('Belge header shows expand/collapse state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpKit(
        tester,
        belgeLight,
        const ProjectHeader(name: 'Tez', collapsed: true, meta: 'm'),
      );
      expect(find.bySemanticsLabel('Aç'), findsOneWidget);
      await pumpKit(tester, belgeLight, const ProjectHeader(name: 'Tez'));
      expect(find.bySemanticsLabel('Daralt'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('ChecklistItemRow answers', (tester) async {
      var done = 0;
      var skipped = 0;
      for (final tokens in [
        sadeLight,
        belgeLight,
        geceDark,
        akisLight,
        pastelLight,
      ]) {
        await pumpKit(
          tester,
          tokens,
          ChecklistItemRow(
            title: 'Tıraş',
            onDone: () => done++,
            onNotNeeded: () => skipped++,
          ),
        );
        await tester.tap(find.text('Yaptım'));
        await tester.tap(find.text('Gerek yok'));
      }
      expect(done, 5);
      expect(skipped, 5);
    });
  });

  group('timer card and budget', () {
    testWidgets('TimerCard toggles in every layout', (tester) async {
      for (final (name, tokens) in allVariants) {
        var toggled = 0;
        await pumpKit(
          tester,
          tokens,
          TimerCard(
            title: 'Yaz',
            caption: 'Tez · çalışıyor',
            remaining: '18:42',
            running: true,
            taskId: 'TEZ-12',
            onToggle: () => toggled++,
          ),
        );
        expect(find.byType(TimerCard), findsOneWidget, reason: name);
        await tester.tap(find.bySemanticsLabel(RegExp('Duraklat')).first);
        expect(toggled, 1, reason: name);
        expect(tester.takeException(), isNull, reason: name);
      }
    });

    testWidgets('paused timer offers resume; Gece draws a ring and the id', (
      tester,
    ) async {
      await pumpKit(
        tester,
        geceDark,
        TimerCard(
          title: 'Yaz',
          caption: 'x',
          remaining: '05:00',
          running: false,
          taskId: 'TEZ-12',
          onToggle: () {},
        ),
      );
      expect(find.bySemanticsLabel('Devam'), findsOneWidget);
      expect(find.byType(TimerRing), findsOneWidget);
      expect(find.text('TEZ-12'), findsOneWidget);
      expect(find.text('05:00 kaldı'), findsOneWidget);
    });

    testWidgets('Sade timer shows big digits, Belge a text button', (
      tester,
    ) async {
      await pumpKit(
        tester,
        sadeLight,
        TimerCard(
          title: 'Yaz',
          caption: 'c',
          remaining: '18:42',
          running: true,
          onToggle: () {},
        ),
      );
      expect(
        tester.widget<Text>(find.text('18:42')).style!.fontSize,
        sadeLight.typography.timerDigits.fontSize,
      );
      await pumpKit(
        tester,
        belgeLight,
        TimerCard(
          title: 'Yaz',
          caption: 'Tez',
          remaining: '18:42',
          running: true,
          onToggle: () {},
        ),
      );
      expect(find.text('Duraklat'), findsOneWidget);
      expect(find.text('Tez · 18:42 kaldı'), findsOneWidget);
    });

    testWidgets('TimerRing clamps progress', (tester) async {
      await pumpKit(
        tester,
        sadeLight,
        const Column(
          children: [
            TimerRing(progress: -1),
            TimerRing(progress: 2, size: 64, strokeWidth: 8),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('BudgetMeter texts per layout', (tester) async {
      const meter = BudgetMeter(
        routineMinutes: 100,
        taskMinutes: 180,
        availableMinutes: 360,
      );
      await pumpKit(tester, sadeLight, meter);
      expect(find.text('4 sa 40 dk planlandı'), findsOneWidget);
      expect(find.text('6 sa kullanılabilir'), findsOneWidget);
      expect(find.text('Rutinler 1 sa 40 dk'), findsOneWidget);
      expect(find.text('Boşta 1 sa 20 dk'), findsOneWidget);

      await pumpKit(tester, belgeLight, meter);
      expect(find.text('Planlanan'), findsOneWidget);
      expect(find.text('4 sa 40 dk / 6 sa'), findsOneWidget);
      expect(find.byType(AppChip), findsOneWidget);

      await pumpKit(tester, geceDark, meter);
      expect(find.text('4:40'), findsOneWidget);
      expect(find.text('6:00'), findsOneWidget);
      expect(find.text('1:20'), findsOneWidget);

      await pumpKit(tester, akisLight, meter);
      expect(find.text('4:40 / 6:00 · 1:20 boşta'), findsOneWidget);

      await pumpKit(tester, pastelLight, meter);
      expect(find.text('4 sa 40 dk planlı'), findsOneWidget);
      expect(
        find.text('6 sa kullanılabilir · 1 sa 20 dk boşta'),
        findsOneWidget,
      );
      expect(find.byType(TimerRing), findsOneWidget);
    });

    testWidgets('BudgetMeter draws its bars at full height', (tester) async {
      const meter = BudgetMeter(
        routineMinutes: 100,
        taskMinutes: 180,
        availableMinutes: 360,
      );
      await pumpKit(tester, sadeLight, meter);
      for (final part in ['routines', 'tasks', 'free']) {
        final size = tester.getSize(find.byKey(ValueKey('budget-bar-$part')));
        expect(size.height, 6, reason: part);
        expect(size.width, greaterThan(0), reason: part);
      }
      await pumpKit(tester, akisLight, meter);
      final planned = find.byKey(const ValueKey('budget-bar-planned'));
      expect(tester.getSize(planned).height, 6);
      expect(tester.getSize(planned).width, greaterThan(0));
    });

    testWidgets('BudgetMeter edge cases: over budget and nothing planned', (
      tester,
    ) async {
      for (final tokens in [sadeLight, akisLight, pastelLight, geceDark]) {
        await pumpKit(
          tester,
          tokens,
          const Column(
            children: [
              BudgetMeter(
                routineMinutes: 300,
                taskMinutes: 300,
                availableMinutes: 360,
              ),
              BudgetMeter(
                routineMinutes: 0,
                taskMinutes: 0,
                availableMinutes: 0,
              ),
              BudgetMeter(
                routineMinutes: 0,
                taskMinutes: 60,
                availableMinutes: 120,
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
      }
      expect(formatClockDuration(0), '0:00');
      expect(formatClockDuration(65), '1:05');
    });
  });

  group('navigation', () {
    final items = [
      const AppTabItem(icon: AppIcons.today, label: 'Bugün'),
      const AppTabItem(icon: AppIcons.calendar, label: 'Takvim'),
      const AppTabItem(icon: AppIcons.projects, label: 'Projeler'),
    ];

    testWidgets('AppTabBar selects and styles the active tab (all layouts)', (
      tester,
    ) async {
      for (final tokens in [
        sadeLight,
        belgeLight,
        geceDark,
        akisLight,
        pastelLight,
      ]) {
        var selected = -1;
        await pumpKit(
          tester,
          tokens,
          AppTabBar(
            items: items,
            selectedIndex: 0,
            onSelected: (i) => selected = i,
          ),
        );
        await tester.tap(find.text('Takvim'));
        expect(selected, 1, reason: tokens.themeId.name);
        final active = tester.widget<Text>(find.text('Bugün')).style!.color;
        final inactive = tester.widget<Text>(find.text('Takvim')).style!.color;
        expect(active, tokens.colors.tabActive);
        expect(inactive, tokens.colors.tabInactive);
      }
    });

    testWidgets('Pastel draws a pill behind the active icon', (tester) async {
      await pumpKit(
        tester,
        pastelLight,
        AppTabBar(items: items, selectedIndex: 1, onSelected: (_) {}),
      );
      final pills = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color ==
                pastelLight.colors.tabIndicator,
      );
      expect(pills, findsOneWidget);
    });

    testWidgets('AppNavRail selects', (tester) async {
      var selected = -1;
      await pumpKit(
        tester,
        sadeLight,
        SizedBox(
          height: 400,
          child: AppNavRail(
            items: items,
            selectedIndex: 2,
            onSelected: (i) => selected = i,
          ),
        ),
      );
      await tester.tap(find.text('Bugün'));
      expect(selected, 0);
      expect(
        tester.widget<Text>(find.text('Projeler')).style!.color,
        sadeLight.colors.tabActive,
      );
    });
  });

  group('search field', () {
    testWidgets('typing reports changes, clear empties', (tester) async {
      final seen = <String>[];
      await pumpKit(
        tester,
        sadeLight,
        AppSearchField(hint: 'Ara', clearLabel: 'Temizle', onChanged: seen.add),
      );
      expect(find.text('Ara'), findsOneWidget);
      expect(find.bySemanticsLabel('Temizle'), findsNothing);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(seen.last, 'abc');
      await tester.tap(find.bySemanticsLabel('Temizle'));
      await tester.pump();
      expect(seen.last, '');
      expect(find.bySemanticsLabel('Temizle'), findsNothing);
    });
  });
}
