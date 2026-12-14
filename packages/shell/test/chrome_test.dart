import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumaleaf_design/lumaleaf_design.dart';
import 'package:lumaleaf_shell/shell.dart';

void main() {
  testWidgets('ToolBar 渲染不溢出', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DefaultTextStyle(
          style: TextStyle(decoration: TextDecoration.none),
          child: SizedBox(
            width: 1000,
            child: ToolBar(c: InkColors.light, page: 12, pages: 148, zoom: 90),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('12'), findsOneWidget);
    expect(find.text(' / 148'), findsOneWidget);
  });

  testWidgets('TabStrip 渲染不溢出', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DefaultTextStyle(
          style: TextStyle(decoration: TextDecoration.none),
          child: SizedBox(
            width: 800,
            height: 60,
            child: TabStrip(
              tabs: ['a.pdf', 'b.pdf'],
              active: 0,
              c: InkColors.light,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('a.pdf'), findsOneWidget);
  });
}
