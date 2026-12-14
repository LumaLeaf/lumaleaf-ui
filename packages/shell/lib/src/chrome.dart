import 'package:flutter/material.dart';
import 'package:lumaleaf_design/lumaleaf_design.dart';

/// 窗口外壳：标题栏按钮、标签条、工具栏、状态栏、侧栏框架。
/// 只吃状态与回调，不认识文档模型。

/// Window chrome
/// ---------------------------------------------------------------------------

class WindowButtons extends StatelessWidget {
  const WindowButtons({
    super.key,
    required this.c,
    this.closeHighlight = false,
    this.onMinimize,
    this.onMaximize,
    this.onClose,
    this.maximized = false,
  });

  final InkColors c;
  final bool closeHighlight;
  final VoidCallback? onMinimize;
  final VoidCallback? onMaximize;
  final VoidCallback? onClose;
  final bool maximized;

  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, {bool close = false, VoidCallback? onTap}) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: M.titleBar,
            alignment: Alignment.center,
            color: close && closeHighlight
                ? const Color(0xFFC42B1C)
                : Colors.transparent,
            child: Icon(
              i,
              size: 11,
              color: close && closeHighlight ? Colors.white : c.textSecondary,
            ),
          ),
        );
    return Row(
      children: [
        b(Icons.remove, onTap: onMinimize),
        b(maximized ? Icons.filter_none : Icons.crop_square, onTap: onMaximize),
        b(Icons.close, close: true, onTap: onClose),
      ],
    );
  }
}

class TabStrip extends StatelessWidget {
  const TabStrip({
    super.key,
    required this.tabs,
    required this.active,
    required this.c,
  });

  final List<String> tabs;
  final int active;
  final InkColors c;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < tabs.length; i++) _tab(tabs[i], i == active),
        const SizedBox(width: 4),
        GhostButton(icon: Icons.add, c: c, size: 26, iconSize: 15),
      ],
    );
  }

  Widget _tab(String title, bool isActive) {
    return Container(
      width: 196,
      height: M.titleBar,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        color: isActive ? c.surface : Colors.transparent,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        border: isActive ? Border(bottom: BorderSide(color: c.surface)) : null,
      ),
      child: Stack(
        children: [
          if (isActive)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 6),
            child: Row(
              children: [
                Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 13,
                  color: isActive ? c.accent : c.textTertiary,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.ui12.copyWith(
                      color: isActive ? c.text : c.textSecondary,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                if (isActive)
                  GhostButton(icon: Icons.close, c: c, size: 20, iconSize: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ToolBar extends StatelessWidget {
  const ToolBar({
    super.key,
    required this.c,
    required this.page,
    required this.pages,
    required this.zoom,
    this.sidebarOpen = true,
    this.fitMode = 'width',
    this.mode = 'continuous',
  });

  final InkColors c;
  final int page;
  final int pages;
  final int zoom;
  final bool sidebarOpen;
  final String fitMode;
  final String mode;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: M.toolbar,
      color: c.chrome,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          GhostButton(
            icon: Icons.view_sidebar_outlined,
            c: c,
            active: sidebarOpen,
          ),
          const VDivider(color: Color(0xFFD1CCC3)),
          GhostButton(icon: Icons.chevron_left, c: c, iconSize: 18),
          _pageField(),
          Text(' / $pages', style: T.num.copyWith(color: c.textTertiary)),
          const SizedBox(width: 4),
          GhostButton(icon: Icons.chevron_right, c: c, iconSize: 18),
          const VDivider(color: Color(0xFFD1CCC3)),
          GhostButton(icon: Icons.remove, c: c, iconSize: 15),
          _zoomLabel(),
          GhostButton(icon: Icons.add, c: c, iconSize: 15),
          const SizedBox(width: 6),
          ToolTextButton(label: '适宽', c: c, active: fitMode == 'width'),
          ToolTextButton(label: '整页', c: c, active: fitMode == 'page'),
          const VDivider(color: Color(0xFFD1CCC3)),
          GhostButton(icon: Icons.rotate_right, c: c),
          GhostButton(
            icon: mode == 'continuous'
                ? Icons.view_agenda_outlined
                : mode == 'spread'
                ? Icons.chrome_reader_mode_outlined
                : Icons.crop_portrait,
            c: c,
            active: true,
          ),
          const Spacer(),
          GhostButton(icon: Icons.search, c: c),
          GhostButton(icon: Icons.more_horiz, c: c),
        ],
      ),
    );
  }

  Widget _pageField() {
    return Container(
      width: 46,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.chromeLine),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$page',
        style: T.num.copyWith(color: c.text, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _zoomLabel() {
    return SizedBox(
      width: 50,
      child: Center(
        child: Text(
          '$zoom%',
          style: T.num.copyWith(color: c.text, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class StatusBar extends StatelessWidget {
  const StatusBar({
    super.key,
    required this.c,
    required this.page,
    required this.pages,
  });

  final InkColors c;
  final int page;
  final int pages;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: M.statusBar,
      color: c.chrome,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Icon(Icons.description_outlined, size: 12, color: c.textTertiary),
          const SizedBox(width: 6),
          Text(
            r'Samples/render-pipeline.pdf',
            style: T.ui11.copyWith(color: c.textTertiary),
          ),
          const SizedBox(width: 10),
          _dot(),
          const SizedBox(width: 10),
          Text(
            '已修复 2 处',
            style: T.ui11.copyWith(color: const Color(0xFFB45309)),
          ),
          const Spacer(),
          Text(
            '第 $page / $pages 页',
            style: T.numSm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(width: 14),
          Text(
            'A4 · 210 × 297 mm',
            style: T.ui11.copyWith(color: c.textTertiary),
          ),
          const SizedBox(width: 14),
          Text('2.1 MB', style: T.numSm.copyWith(color: c.textTertiary)),
        ],
      ),
    );
  }

  Widget _dot() => Container(
    width: 3,
    height: 3,
    decoration: BoxDecoration(color: c.textTertiary, shape: BoxShape.circle),
  );
}

/// ---------------------------------------------------------------------------
/// Sidebar
/// ---------------------------------------------------------------------------

class SidebarFrame extends StatelessWidget {
  const SidebarFrame({
    super.key,
    required this.c,
    required this.icons,
    required this.body,
    this.selected = 0,
  });

  final InkColors c;
  final List<IconData> icons;
  final Widget body;
  final int selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: M.sidebar,
      decoration: BoxDecoration(
        color: c.sidebar,
        border: Border(right: BorderSide(color: c.sidebarLine)),
      ),
      child: Column(
        children: [
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < icons.length; i++)
                  Expanded(
                    child: Container(
                      height: 26,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: i == selected ? c.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: i == selected
                            ? Border.all(color: c.sidebarLine)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icons[i],
                        size: 15,
                        color: i == selected ? c.accent : c.textTertiary,
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_left, size: 16, color: c.textTertiary),
                const SizedBox(width: 4),
              ],
            ),
          ),
          HDivider(color: c.sidebarLine),
          Expanded(child: body),
        ],
      ),
    );
  }
}
