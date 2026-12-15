part of 'reader_chrome.dart';

/// 首页和阅读页共用的无边框窗口标题栏。窗口拖动由宿主处理。
class ReaderTitleBar extends StatelessWidget {
  const ReaderTitleBar({
    super.key,
    required this.c,
    required this.titles,
    this.paths,
    required this.active,
    this.home = false,
    this.onSelect,
    this.onClose,
    this.onTabContextMenu,
    this.onOpen,
    this.onHome,
    this.onSettings,
    this.onHomeSearch,
    this.onMinimize,
    this.onMaximize,
    this.onWindowClose,
    this.density = 1,
    this.maximized = false,
  });

  static const readerHeight = 44.0;
  final InkColors c;
  final List<String> titles;
  final List<String>? paths;
  final int active;
  final bool home, maximized;
  final ValueChanged<int>? onSelect, onClose;
  /// Called on a secondary click on a tab. The index is the clicked tab, which
  /// may differ from [active]; implementations should not assume the click
  /// activated it. The position is in global coordinates for anchoring a menu.
  final void Function(int index, Offset globalPosition)? onTabContextMenu;
  final VoidCallback? onOpen,
      onHome,
      onSettings,
      onHomeSearch,
      onMinimize,
      onMaximize,
      onWindowClose;
  final double density;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final tight = box.maxWidth < 720;
        final tiny = box.maxWidth < 420;
        return Material(
          color: home ? c.surface : c.chrome,
          child: Container(
            height: home ? 62 * density : readerHeight,
            padding: EdgeInsets.only(
              left: tight
                  ? 6
                  : home
                  ? 26
                  : 15,
              right: 4,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.chromeLine)),
            ),
            child: Row(
              children: [
                if (!tiny) ...[
                  BrandMark.onSurface(
                    size: home ? 33 : 27,
                    surface: home ? c.surface : c.chrome,
                  ),
                  const SizedBox(width: 9),
                ],
                if (home) ...[
                  if (!tight)
                    Text(
                      'LumaLeaf',
                      style: T.ui12.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                        letterSpacing: -1,
                        color: c.text,
                      ),
                    ),
                  const Spacer(),
                  if (active >= 0 && active < titles.length)
                    _icon(
                      c,
                      Icons.keyboard_return,
                      '返回 ${titles[active]}',
                      () => onSelect?.call(active),
                    ),
                  _icon(c, Icons.search, '搜索最近文档 (Ctrl+K)', onHomeSearch),
                  const SizedBox(width: 5),
                ] else ...[
                  _icon(c, Icons.home_outlined, '主页', onHome),
                  if (!tight) const SizedBox(width: 9),
                  Expanded(
                    child: ReaderTabStrip(
                      titles: titles,
                      paths: paths,
                      active: active,
                      c: c,
                      onSelect: onSelect,
                      onClose: onClose,
                      onTabContextMenu: onTabContextMenu,
                      onAdd: onOpen,
                    ),
                  ),
                ],
                _icon(c, Icons.settings_outlined, '外观设置', onSettings),
                if (home) ...[
                  SizedBox(width: tight ? 4 : 15),
                  if (tiny)
                    _icon(
                      c,
                      Icons.folder_open_outlined,
                      '打开文件 (Ctrl+O)',
                      onOpen,
                    )
                  else
                    _openButton(tight),
                ],
                VerticalDivider(
                  width: tight ? 8 : 30,
                  indent: 12,
                  endIndent: 12,
                  color: c.chromeLine,
                ),
                for (final (icon, label, action) in [
                  (Icons.remove, '最小化', onMinimize),
                  (
                    maximized ? Icons.filter_none : Icons.crop_square,
                    maximized ? '还原' : '最大化',
                    onMaximize,
                  ),
                  (Icons.close, '关闭窗口', onWindowClose),
                ])
                  _icon(
                    c,
                    icon,
                    label,
                    action,
                    width: tight ? 31 : 42,
                    iconSize: 15,
                    destructive: icon == Icons.close,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _openButton(bool tight) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: c.solid,
        foregroundColor: Colors.white,
        minimumSize: Size(0, 34 * density),
        padding: EdgeInsets.symmetric(horizontal: tight ? 9 : 15),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      onPressed: onOpen,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.folder_open_outlined, size: 17),
          const SizedBox(width: 9),
          Text(
            '打开文件',
            style: T.ui12.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          if (!tight) ...[
            const SizedBox(width: 9),
            const Text('Ctrl O', style: T.ui11),
          ],
        ],
      ),
    );
  }
}

class ReaderTabStrip extends StatelessWidget {
  const ReaderTabStrip({
    super.key,
    required this.titles,
    this.paths,
    required this.active,
    required this.c,
    this.onSelect,
    this.onClose,
    this.onTabContextMenu,
    this.onAdd,
  });

  final List<String> titles;
  final List<String>? paths;
  final int active;
  final InkColors c;
  final ValueChanged<int>? onSelect, onClose;
  final void Function(int index, Offset globalPosition)? onTabContextMenu;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: c.chrome,
      child: LayoutBuilder(
        builder: (context, box) {
          final available = box.maxWidth - (onAdd == null ? 0 : 36);
          final overflow = titles.isNotEmpty && titles.length * 114 > available;
          final room = available - (overflow ? 32 : 0);
          final count = overflow
              ? (room / 114).floor().clamp(1, titles.length)
              : titles.length;
          final first = (active - count + 1).clamp(0, titles.length - count);
          final width = count == 0
              ? 0.0
              : (room / count).clamp(
                  0.0,
                  (MediaQuery.sizeOf(context).width * .17).clamp(155.0, 237.0),
                );
          return SizedBox(
            height: ReaderTitleBar.readerHeight,
            child: Row(
              children: [
                for (var i = first; i < first + count; i++)
                  if (width >= 60)
                    SizedBox(width: width, child: _tab(i, width)),
                if (overflow)
                  PopupMenuButton<int>(
                    tooltip: '所有标签',
                    color: c.surface,
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: EdgeInsets.zero,
                    icon: Icon(Icons.expand_more, size: 18, color: c.text),
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(32),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onSelected: onSelect,
                    itemBuilder: (_) => [
                      for (var i = 0; i < titles.length; i++)
                        PopupMenuItem(
                          value: i,
                          height: 36,
                          child: Tooltip(
                            message: _path(i),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: i == active
                                      ? Icon(
                                          Icons.check,
                                          size: 16,
                                          color: c.accent,
                                        )
                                      : null,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        titles[i],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.ui12.copyWith(
                                          color: c.text,
                                          fontWeight: i == active
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                      if (_path(i) != titles[i] &&
                                          titles.indexOf(titles[i]) !=
                                              titles.lastIndexOf(titles[i]))
                                        Text(
                                          _path(i),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: T.ui11.copyWith(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                if (onAdd != null && box.maxWidth >= 68) ...[
                  const SizedBox(width: 4),
                  _icon(c, Icons.add, '打开文件 (Ctrl+O)', onAdd),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _path(int index) => paths?.elementAtOrNull(index) ?? titles[index];

  Widget _tab(int i, double width) {
    final selected = active == i;
    final color = selected ? c.text : c.textSecondary;
    const radius = BorderRadius.vertical(top: Radius.circular(7));
    return Padding(
      padding: const EdgeInsets.only(top: 5, right: 3),
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: selected ? c.surface : c.chrome,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        child: GestureDetector(
          onTertiaryTapUp: onClose == null ? null : (_) => onClose!(i),
          onSecondaryTapDown: onTabContextMenu == null
              ? null
              : (details) => onTabContextMenu!(i, details.globalPosition),
          child: Semantics(
            selected: selected,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              hoverColor: selected ? Colors.transparent : c.hover,
              highlightColor: c.pressed,
              onTap: onSelect == null ? null : () => onSelect!(i),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      width: 2,
                      color: selected ? c.accent : Colors.transparent,
                    ),
                  ),
                ),
                padding: EdgeInsets.only(left: width >= 114 ? 13 : 4, right: 7),
                child: Row(
                  children: [
                    if (width >= 114) ...[
                      Icon(
                        Icons.description_outlined,
                        size: 15,
                        color: selected ? c.accent : color,
                      ),
                      const SizedBox(width: 9),
                    ],
                    Expanded(
                      child: Tooltip(
                        message: _path(i),
                        child: Text(
                          titles[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: T.ui12.copyWith(
                            fontSize: 13,
                            color: color,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    if (onClose != null)
                      _icon(
                        c,
                        Icons.close,
                        '关闭 ${titles[i]}',
                        () => onClose!(i),
                        size: 22,
                        iconSize: 14,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
