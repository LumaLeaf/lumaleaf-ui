import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumaleaf_design/lumaleaf_design.dart';
import 'package:lumaleaf_shell/shell.dart';

void main() {
  const c = InkColors.light;
  Finder glyph(LeafGlyph value) => find.byWidgetPredicate(
    (widget) => widget is LeafIcon && widget.glyph == value,
  );
  final titles = List.generate(
    15,
    (i) => 'Document with a very long name $i.pdf',
  );
  testWidgets('状态栏仅显示真实修复次数，并说明原文件未改动', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> render(int? count, double width, InkColors colors) async {
      await tester.binding.setSurfaceSize(Size(width, 300));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: ReaderStatusBar(
              c: colors,
              path: titles.first,
              page: 16,
              pages: 78,
              note: '41.6 MB',
              pageSize: 'A4 · 210 × 297 mm',
              repairCount: count,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }

    for (final count in [null, 0]) {
      await render(count, 1000, c);
      expect(glyph(LeafGlyph.repair), findsNothing);
      expect(glyph(LeafGlyph.flow), findsOneWidget);
      expect(find.text('连续阅读'), findsOneWidget);
    }
    for (final colors in [c, InkColors.dark]) {
      await render(2, 900, colors);
      expect(find.text('已修复 2 处'), findsOneWidget);
      expect(find.text('连续阅读'), findsOneWidget);
      expect(find.text('41.6 MB'), findsOneWidget);
      expect(find.byTooltip('已修复 2 处\n修复仅用于本次阅读，原文件未改动。'), findsOneWidget);
      for (final width in [320.0, 360.0, 465.0, 600.0, 720.0]) {
        await render(12123, width, colors);
        expect(glyph(LeafGlyph.repair), findsOneWidget);
      }
    }
    await render(0, 900, c);
    expect(find.textContaining('已修复'), findsNothing);
  });

  testWidgets('手型工具可切换，临时启用时显示选中态', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderToolBar(
            c: c,
            page: 1,
            pages: 3,
            zoom: 100,
            onToggleHand: () => taps++,
            handActive: true,
          ),
        ),
      ),
    );
    final hand = find.ancestor(
      of: glyph(LeafGlyph.hand),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(hand).isSelected, isTrue);
    await tester.tap(hand);
    expect(taps, 1);
  });

  testWidgets('翻叶标志保留品牌色，阅读工具跟随主题和选中状态', (tester) async {
    for (final dark in [false, true]) {
      final colors = InkColors.graphite(
        isDark: dark,
        palette: InkPalette.cobalt,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ReaderTitleBar(c: colors, titles: const ['a.pdf'], active: 0),
                ReaderToolBar(
                  c: colors,
                  page: 1,
                  pages: 3,
                  zoom: 100,
                  onFitPage: () {},
                  onFitWidth: () {},
                  onBookmark: () {},
                  fitWidth: !dark,
                  bookmarked: dark,
                ),
                Expanded(
                  child: ReaderSidebar(
                    c: colors,
                    glyphs: const [LeafGlyph.tiles, LeafGlyph.outline],
                    body: const SizedBox(),
                    onSelect: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final mark = tester.widget<BrandMark>(find.byType(BrandMark));
      expect(mark.accent, InkPalette.graphite.accent(dark));
      final selected = glyph(dark ? LeafGlyph.whole : LeafGlyph.width);
      expect(tester.getSize(selected), const Size.square(18));
      expect(IconTheme.of(tester.element(selected)).color, colors.accent);
      expect(tester.widget<LeafIcon>(glyph(LeafGlyph.bookmark)).active, dark);
      expect(tester.widget<LeafIcon>(glyph(LeafGlyph.tiles)).active, isTrue);
      expect(tester.widget<LeafIcon>(glyph(LeafGlyph.outline)).active, isFalse);
    }
  });

  testWidgets('标题栏和工具栏适配窗口宽度、密度与长文件名', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [360.0, 450.0, 560.0, 700.0, 720.0, 1360.0]) {
      await tester.binding.setSurfaceSize(Size(width, 750));
      for (final density in [.85, 1.0, 1.15]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  ReaderTitleBar(
                    c: c,
                    titles: titles,
                    active: 14,
                    home: true,
                    density: density,
                  ),
                  ReaderTitleBar(
                    c: c,
                    titles: titles,
                    active: 14,
                    density: density,
                    onClose: (_) {},
                    onOpen: () {},
                  ),
                  ReaderToolBar(
                    c: c,
                    page: 9999,
                    pages: 12000,
                    zoom: 1100,
                    density: density,
                    onBookmark: () {},
                    onToggleHand: () {},
                    more: PopupMenuButton<int>(itemBuilder: (_) => []),
                  ),
                  const Expanded(
                    child: ReaderSidebar(
                      c: c,
                      icons: [Icons.bookmark],
                      body: SizedBox(),
                    ),
                  ),
                  ReaderStatusBar(
                    c: c,
                    path: titles.first,
                    page: 9999,
                    pages: 12000,
                    density: density,
                    note: 'Mock',
                    pageSize: 'A4 · 210 × 297 mm',
                    zoom: 1100,
                  ),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$width × $density');
        expect(find.byTooltip('所有标签'), findsOneWidget);
      }
    }
  });

  testWidgets('首页返回当前文档，标签、书签和页面导航分别触发对应操作', (tester) async {
    var selected = -1;
    var closed = -1;
    var bookmarks = 0;
    var jumps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ReaderTitleBar(
                c: c,
                titles: titles,
                active: 4,
                home: true,
                onSelect: (i) => selected = i,
              ),
              ReaderTitleBar(
                c: c,
                titles: titles,
                active: 4,
                onSelect: (i) => selected = i,
                onClose: (i) => closed = i,
              ),
              ReaderToolBar(
                c: c,
                page: 12,
                pages: 48,
                zoom: 125,
                onBookmark: () => bookmarks++,
                onPageTap: () => jumps++,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('返回 ${titles[4]}'));
    expect(selected, 4);
    await tester.tap(find.byTooltip('关闭 ${titles[4]}'));
    expect(closed, 4);
    await tester.tap(find.byTooltip('所有标签'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(titles.first).last);
    await tester.pumpAndSettle();
    expect(selected, 0);
    await tester.tap(find.byTooltip('添加书签'));
    await tester.tap(find.text('12'));
    expect(bookmarks, 1);
    expect(jumps, 1);
  });

  testWidgets('中键关闭非活动标签且不切换当前文档，同名文档显示路径', (tester) async {
    var selected = 0;
    final closed = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderTitleBar(
            c: c,
            titles: const ['a.pdf', 'a.pdf'],
            paths: const ['first/a.pdf', 'second/a.pdf'],
            active: 0,
            onClose: closed.add,
            onSelect: (value) => selected = value,
          ),
        ),
      ),
    );
    final tab = find.byTooltip('second/a.pdf');
    expect(tab, findsOneWidget);
    final pointer = await tester.startGesture(
      tester.getCenter(tab),
      kind: PointerDeviceKind.mouse,
      buttons: kMiddleMouseButton,
    );
    await pointer.up();
    await tester.pumpAndSettle();
    expect(closed, [1]);
    expect(selected, 0);
    await tester.tap(tab);
    expect(selected, 1);
  });

  testWidgets('右键报告目标标签与位置，不切换或关闭标签', (tester) async {
    var selected = -1;
    final closed = <int>[];
    final contextTabs = <int>[];
    final positions = <Offset>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderTitleBar(
            c: c,
            titles: const ['a.pdf', 'b.pdf'],
            paths: const [r'C:\Docs\a.pdf', r'C:\Docs\b.pdf'],
            active: 0,
            onClose: closed.add,
            onSelect: (value) => selected = value,
            onTabContextMenu: (index, position) {
              contextTabs.add(index);
              positions.add(position);
            },
          ),
        ),
      ),
    );
    final tab = find.byTooltip(r'C:\Docs\b.pdf');
    final center = tester.getCenter(tab);
    final pointer = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await pointer.up();
    await tester.pumpAndSettle();
    expect(contextTabs, [1]);
    expect(positions.single, center);
    expect(closed, isEmpty);
    expect(selected, -1);
  });

  testWidgets('从预设或输入百分比设置缩放，拒绝超出范围的值', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderToolBar(
            c: c,
            page: 3,
            pages: 5,
            zoom: 123,
            onZoomPercent: changes.add,
            manualZoom: true,
          ),
        ),
      ),
    );
    for (final mode in ['适合宽度', '适合整页']) {
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip(mode),
                matching: find.byType(IconButton),
              ),
            )
            .isSelected,
        false,
      );
    }
    Future<void> choose(String label) async {
      await tester.tap(find.text('123%'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await choose('150%');
    expect(changes, [150]);
    await choose('自定义比例…');
    await tester.enterText(find.byType(TextField), '999');
    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();
    expect(find.text('请输入 25 到 400 之间的整数'), findsOneWidget);
    expect(changes, [150]);
    await tester.enterText(find.byType(TextField), '137%');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(changes, [150, 137]);
    expect(find.byType(TextField), findsNothing);
  });
}
