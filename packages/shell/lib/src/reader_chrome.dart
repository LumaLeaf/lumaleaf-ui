import 'package:flutter/material.dart';
import 'package:lumaleaf_design/lumaleaf_design.dart';

/// 产品级外壳组件：带回调的标签条、工具栏、状态栏、侧栏框架。
///
/// 与 `chrome.dart` 里的静态版本并存：静态版本只用于设计画廊，
/// 这里的版本才是产品组合用的（回调由组合根注入）。

part 'reader_title_bar.dart';

Widget _icon(
  InkColors c,
  IconData icon,
  String label,
  VoidCallback? action, {
  double size = 32,
  double? width,
  double iconSize = 18,
  bool destructive = false,
}) => _button(
  c,
  Icon(icon),
  label,
  action,
  size: size,
  width: width,
  iconSize: iconSize,
  destructive: destructive,
);

Widget _button(
  InkColors c,
  Widget icon,
  String label,
  VoidCallback? action, {
  bool selected = false,
  double size = 32,
  double? width,
  double iconSize = 18,
  bool destructive = false,
}) {
  return SizedBox(
    width: width ?? size,
    height: size,
    child: IconButton(
      tooltip: label,
      onPressed: action,
      isSelected: selected,
      iconSize: iconSize,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return c.text.withValues(alpha: .32);
          }
          if (destructive && s.contains(WidgetState.hovered)) {
            return Colors.white;
          }
          return selected ? c.accent : c.text;
        }),
        backgroundColor: WidgetStatePropertyAll(
          selected ? c.accentSoft : Colors.transparent,
        ),
        overlayColor: WidgetStateProperty.resolveWith((s) {
          if (destructive && s.contains(WidgetState.hovered)) {
            return const Color(0xffca2929);
          }
          if (s.contains(WidgetState.pressed)) return c.pressed;
          if (s.contains(WidgetState.focused) ||
              s.contains(WidgetState.hovered)) {
            return c.hover;
          }
          return null;
        }),
      ),
      icon: icon,
    ),
  );
}

class ReaderToolBar extends StatelessWidget {
  const ReaderToolBar({
    super.key,
    required this.c,
    required this.page,
    required this.pages,
    required this.zoom,
    this.sidebarOpen = true,
    this.fitWidth = true,
    this.canGoBack = true,
    this.canGoForward = true,
    this.onToggleSidebar,
    this.onToggleHand,
    this.handActive = false,
    this.onPrevPage,
    this.onHistoryBack,
    this.onHistoryForward,
    this.canGoBackHistory = false,
    this.canGoForwardHistory = false,
    this.onRotate,
    this.onToggleLayout,
    this.layout = 'continuous',
    this.onNextPage,
    this.onZoomIn,
    this.onZoomOut,
    this.onZoomPercent,
    this.manualZoom = false,
    this.onFitWidth,
    this.onFitPage,
    this.onSearch,
    this.onMore,
    this.more,
    this.onPageTap,
    this.onBookmark,
    this.bookmarked = false,
    this.density = 1,
  });

  final InkColors c;
  final int page;
  final int pages;
  final int zoom;
  final bool sidebarOpen;
  final bool fitWidth;
  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback? onToggleSidebar;
  final VoidCallback? onToggleHand;
  final bool handActive;
  final VoidCallback? onPrevPage;
  final VoidCallback? onHistoryBack;
  final VoidCallback? onHistoryForward;
  final bool canGoBackHistory;
  final bool canGoForwardHistory;
  final VoidCallback? onRotate;
  final VoidCallback? onToggleLayout;
  final String layout;
  final VoidCallback? onNextPage;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final ValueChanged<int>? onZoomPercent;
  final bool manualZoom;
  final VoidCallback? onFitWidth;
  final VoidCallback? onFitPage;
  final VoidCallback? onSearch;
  final VoidCallback? onMore;
  final Widget? more;
  final VoidCallback? onPageTap;

  final VoidCallback? onBookmark;
  final bool bookmarked;
  final double density;
  static double heightFor(double density) => 50 * density;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: c.surface,
      child: Container(
        height: heightFor(density),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.chromeLine)),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final small = width < 690;
            final size = small ? 29.0 : 32 * density;
            final compact = width < 565;
            final number = T.ui12.copyWith(
              fontSize: 13,
              color: c.text,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
            Widget tool(IconData icon, String label, VoidCallback? action) =>
                _icon(c, icon, label, action, size: size);
            Widget leafTool(
              LeafGlyph glyph,
              String label,
              VoidCallback? action, {
              bool selected = false,
            }) => _button(
              c,
              LeafIcon(glyph, active: selected),
              label,
              action,
              selected: selected,
              size: size,
            );
            return Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        leafTool(
                          LeafGlyph.sidebar,
                          '切换侧栏 (Ctrl+B)',
                          onToggleSidebar,
                          selected: sidebarOpen,
                        ),
                        if (onToggleHand != null)
                          leafTool(
                            LeafGlyph.hand,
                            '手型工具 (H) · 按住空格临时拖动',
                            onToggleHand,
                            selected: handActive,
                          ),
                        if (!small) ...[
                          const SizedBox(width: 10),
                          tool(
                            Icons.arrow_back,
                            '后退',
                            canGoBackHistory ? onHistoryBack : null,
                          ),
                          tool(
                            Icons.arrow_forward,
                            '前进',
                            canGoForwardHistory ? onHistoryForward : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width * .68),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        tool(
                          Icons.keyboard_arrow_up,
                          '上一页',
                          canGoBack ? onPrevPage : null,
                        ),
                        Tooltip(
                          message: '跳转到页面',
                          child: InkWell(
                            onTap: onPageTap,
                            borderRadius: BorderRadius.circular(5),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 43),
                              height: size - 4,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: c.chromeLine),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Center(
                                child: Text('$page', style: number),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Text(
                            ' / $pages',
                            style: number.copyWith(color: c.textSecondary),
                          ),
                        ),
                        tool(
                          Icons.keyboard_arrow_down,
                          '下一页',
                          canGoForward ? onNextPage : null,
                        ),
                        SizedBox(
                          height: 17,
                          child: VerticalDivider(
                            color: c.chromeLine,
                            width: 19,
                          ),
                        ),
                        tool(Icons.remove, '缩小', onZoomOut),
                        _zoomControl(context, number, size),
                        tool(Icons.add, '放大', onZoomIn),
                        leafTool(
                          LeafGlyph.width,
                          '适合宽度',
                          onFitWidth,
                          selected: !manualZoom && fitWidth,
                        ),
                        leafTool(
                          LeafGlyph.whole,
                          '适合整页',
                          onFitPage,
                          selected: !manualZoom && !fitWidth,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        tool(Icons.search, '查找 (Ctrl+F)', onSearch),
                        if (onBookmark != null && !compact)
                          leafTool(
                            LeafGlyph.bookmark,
                            bookmarked ? '删除书签' : '添加书签',
                            onBookmark,
                            selected: bookmarked,
                          ),
                        if (more != null)
                          SizedBox.square(dimension: size, child: more)
                        else
                          tool(Icons.more_horiz, '更多', onMore),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _zoomControl(BuildContext context, TextStyle number, double height) {
    final change = onZoomPercent;
    final label = Text('$zoom%', style: number);
    if (change == null) {
      return SizedBox(
        width: 58,
        child: FittedBox(fit: BoxFit.scaleDown, child: label),
      );
    }
    return PopupMenuButton<int>(
      tooltip: '缩放比例',
      color: c.surface,
      position: PopupMenuPosition.under,
      borderRadius: BorderRadius.circular(5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: c.chromeLine),
      ),
      elevation: 4,
      onSelected: (value) async {
        if (value != 0) {
          change(value);
          return;
        }
        final percent = await showDialog<int>(
          context: context,
          builder: (_) => _ZoomDialog(c: c, zoom: zoom),
        );
        if (context.mounted && percent != null) change(percent);
      },
      itemBuilder: (_) => [
        for (final percent in const [25, 50, 75, 100, 125, 150, 200, 300, 400])
          PopupMenuItem(
            value: percent,
            height: 34,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: manualZoom && percent == zoom
                      ? Icon(Icons.check, size: 16, color: c.accent)
                      : null,
                ),
                Text('$percent%', style: number),
              ],
            ),
          ),
        const PopupMenuDivider(height: 9),
        PopupMenuItem(
          value: 0,
          height: 36,
          child: Text('自定义比例…', style: number),
        ),
      ],
      child: SizedBox(
        width: 68,
        height: height,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: label),
            ),
            Icon(Icons.expand_more, size: 15, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ZoomDialog extends StatefulWidget {
  const _ZoomDialog({required this.c, required this.zoom});
  final InkColors c;
  final int zoom;

  @override
  State<_ZoomDialog> createState() => _ZoomDialogState();
}

class _ZoomDialogState extends State<_ZoomDialog> {
  late final input = TextEditingController(text: widget.zoom.toString())
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.zoom.toString().length,
    );
  bool invalid = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void submit() {
    final percent = int.tryParse(
      input.text.trim().replaceFirst(RegExp(r'%$'), ''),
    );
    if (percent == null || percent < 25 || percent > 400) {
      setState(() => invalid = true);
      return;
    }
    Navigator.pop(context, percent);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AlertDialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        '自定义缩放',
        style: T.ui16.copyWith(color: c.text, fontWeight: FontWeight.w600),
      ),
      content: TextField(
        controller: input,
        autofocus: true,
        keyboardType: TextInputType.number,
        style: T.ui14.copyWith(color: c.text),
        onSubmitted: (_) => submit(),
        onChanged: (_) {
          if (invalid) setState(() => invalid = false);
        },
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          suffixText: '%',
          helperText: '25% – 400%',
          errorText: invalid ? '请输入 25 到 400 之间的整数' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('取消', style: T.ui13.copyWith(color: c.textSecondary)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: c.solid,
            foregroundColor: Colors.white,
          ),
          onPressed: submit,
          child: const Text('应用'),
        ),
      ],
    );
  }
}

class ReaderStatusBar extends StatelessWidget {
  const ReaderStatusBar({
    super.key,
    required this.c,
    required this.path,
    required this.page,
    required this.pages,
    this.zoom,
    this.pageSize,
    this.note,
    this.noteColor,
    this.repairCount,
    this.density = 1,
    this.layout = 'continuous',
  });
  final InkColors c;
  final String path, layout;
  final int page, pages;
  final int? zoom, repairCount;
  final String? pageSize, note;
  final Color? noteColor;
  final double density;
  static double heightFor(double density) => 26 * density;

  Widget _readingStatus(TextStyle style) {
    final single = layout == 'single';
    final count = repairCount;
    return LayoutBuilder(
      builder: (context, box) {
        final layoutLabel = Tooltip(
          message: path,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (box.maxWidth >= 72) ...[
                LeafIcon(
                  single ? LeafGlyph.single : LeafGlyph.flow,
                  size: 13,
                  color: c.textSecondary,
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  single ? '单页阅读' : '连续阅读',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        );
        if (count == null || count <= 0) return layoutLabel;
        final label = '已修复 $count 处';
        return Row(
          children: [
            if (box.maxWidth >= 210) ...[
              layoutLabel,
              const SizedBox(width: 12),
              SizedBox(
                width: 1,
                height: 12,
                child: ColoredBox(color: c.chromeLine),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Tooltip(
                message: '$label\n修复仅用于本次阅读，原文件未改动。',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (box.maxWidth >= 16)
                      LeafIcon(LeafGlyph.repair, size: 13, color: c.accent),
                    if (box.maxWidth >= 92) ...[
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(
                            color: c.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = T.ui11.copyWith(color: c.textSecondary);
    return Container(
      height: heightFor(density),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.chromeLine)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          spacing: 14,
          children: [
            Expanded(child: _readingStatus(style)),
            if (note != null && box.maxWidth > 580)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.2),
                child: Text(
                  note!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: noteColor),
                ),
              ),
            if (pageSize != null && box.maxWidth > 580)
              Text(pageSize!, style: style),
            if (zoom != null && box.maxWidth > 450)
              Text('$zoom%', style: style),
            Text('第 $page 页，共 $pages 页', style: style),
            if (box.maxWidth > 310)
              SizedBox(
                width: 84,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(3),
                  value: pages <= 0 ? 0 : (page / pages).clamp(0.0, 1.0),
                  color: c.accent,
                  backgroundColor: c.chromeLine,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ReaderSidebar extends StatelessWidget {
  const ReaderSidebar({
    super.key,
    required this.c,
    List<IconData>? icons,
    List<LeafGlyph>? glyphs,
    required this.body,
    this.selected = 0,
    this.onSelect,
    this.onCollapse,
    this.expanded = true,
    this.labels = const ['缩略图', '目录', '搜索'],
    this.density = 1,
  }) : assert((icons == null) != (glyphs == null)),
       icons = icons ?? const [],
       glyphs = glyphs ?? const [];

  static const railWidth = 52.0;
  final InkColors c;
  final List<IconData> icons;
  final List<LeafGlyph> glyphs;
  final List<String> labels;
  final Widget body;
  final int selected;
  final ValueChanged<int>? onSelect;
  final VoidCallback? onCollapse;
  final bool expanded;
  final double density;

  String label(int i) =>
      i >= 0 && i < labels.length ? labels[i] : '面板 ${i + 1}';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expanded ? M.sidebar : railWidth,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: c.surface,
            child: Container(
              width: railWidth,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: c.sidebarLine)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  spacing: 10,
                  children: [
                    for (var i = 0; i < icons.length + glyphs.length; i++)
                      _button(
                        c,
                        glyphs.isEmpty
                            ? Icon(icons[i])
                            : LeafIcon(
                                glyphs[i],
                                active: expanded && i == selected,
                              ),
                        label(i),
                        onSelect == null ? null : () => onSelect!(i),
                        selected: expanded && i == selected,
                        size: 32 * density,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Expanded(
              child: Material(
                color: c.sidebar,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: c.sidebarLine)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 7, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label(selected),
                                style: T.ui12.copyWith(
                                  color: c.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            _icon(
                              c,
                              Icons.chevron_left,
                              '收起侧栏',
                              onCollapse,
                              iconSize: 16,
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
