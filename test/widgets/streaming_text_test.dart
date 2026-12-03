import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/widgets/streaming_text.dart';

/// The text currently on screen, without the caret's placeholder character.
String shown(WidgetTester tester) {
  final text = tester.widget<Text>(find.byType(Text)).textSpan!.toPlainText();
  return text.replaceAll('\uFFFC', '');
}

Widget host(String text, {bool active = true}) {
  return MaterialApp(
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: StreamingText(text: text, active: active))),
  );
}

void main() {
  testWidgets('reveals arriving text a few characters at a time', (tester) async {
    const full = 'abcdefghijklmnop';
    await tester.pumpWidget(host(full));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final text = shown(tester);
    expect(text, isNotEmpty);
    expect(text.length, lessThan(full.length));
    expect(full.startsWith(text), isTrue);
  });

  testWidgets('finishes the rest quickly once the stream ends', (tester) async {
    const full = 'abcdefghijklmnop';
    await tester.pumpWidget(host(full));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester).length, lessThan(full.length));

    await tester.pumpWidget(host(full, active: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(shown(tester), full);
  });

  testWidgets('shows completed text at once', (tester) async {
    await tester.pumpWidget(host('已经完成的译文', active: false));
    await tester.pump();
    expect(shown(tester), '已经完成的译文');
  });

  testWidgets('starts the new translation over when the text is replaced', (tester) async {
    await tester.pumpWidget(host('第一段译文比较长一些', active: false));
    await tester.pump();
    expect(shown(tester), '第一段译文比较长一些');

    await tester.pumpWidget(host('新译文', active: true));
    await tester.pump();
    expect(shown(tester), isEmpty);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final text = shown(tester);
    expect('新译文'.startsWith(text), isTrue);
  });

  testWidgets('keeps revealing after a pause between chunks', (tester) async {
    await tester.pumpWidget(host('早', active: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), '早');

    // The ticker stopped when it caught up; the next chunk starts it again.
    await tester.pumpWidget(host('早，后面的内容接着来', active: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final text = shown(tester);
    expect(text.startsWith('早，'), isTrue);
    expect(text.length, greaterThan(1));
  });

  testWidgets('never cuts an emoji in half', (tester) async {
    const full = 'a🙂b🙂c🙂d';
    await tester.pumpWidget(host(full));
    for (var i = 0; i < 8; i++) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final text = shown(tester);
      expect(full.startsWith(text), isTrue);
      if (text.isNotEmpty) {
        // Ending on a high surrogate would mean the pair was cut in half.
        final last = text.codeUnitAt(text.length - 1);
        expect(last >= 0xD800 && last <= 0xDBFF, isFalse);
      }
    }
  });
}
