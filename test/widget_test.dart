import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/app.dart';
import 'package:loctrans/app_services.dart';
import 'package:loctrans/core/model_service.dart';
import 'package:loctrans/core/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// Lets animations settle and queued work run.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Finds the translate button by its label, wherever the page lays it out.
Finder translateButton() => find.ancestor(
  of: find.text('翻译'),
  matching: find.bySubtype<FilledButton>(),
);

void main() {
  final source = ModelSource.parse('https://example.com/models/model.gguf');

  late FakeEngine engine;
  late FakeDownloadManager manager;
  late AppServices services;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    engine = FakeEngine();
    manager = FakeDownloadManager();
    services = AppServices(
      settings: SettingsController(await SharedPreferences.getInstance())..load(),
      model: ModelService(engine: engine, source: source, downloadManager: manager),
    );
  });

  /// Starts the app after looking for a downloaded model, as startup does.
  Future<void> startApp(WidgetTester tester) async {
    await services.model.init();
    await tester.pumpWidget(LocTransApp(services: services));
    await settle(tester);
  }

  /// Downloads the model before the app looks for it.
  void withDownloadedModel() {
    manager.entry = FakeDownloadManager.entryFor(source);
  }

  testWidgets('offers the download first, and loads the model only when translating', (
    tester,
  ) async {
    await startApp(tester);

    expect(find.text('下载本地模型'), findsOneWidget);
    expect(find.textContaining('507.9 MB'), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(translateButton()).onPressed, isNull);

    await tester.tap(find.text('下载'));
    await settle(tester);

    expect(find.text('下载本地模型'), findsNothing);
    expect(find.text('模型已下载，点击翻译时才会加载到内存'), findsOneWidget);
    expect(engine.loads, 0);

    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.pump();
    await tester.tap(translateButton());
    await tester.pump();
    expect(engine.loads, 1);
    expect(find.text('停止'), findsOneWidget);

    engine.emit('你好');
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.textContaining('你好'), findsOneWidget);

    engine.finish();
    await settle(tester);
    expect(find.text('你好'), findsOneWidget);
    expect(find.text('Qwen3.5-0.8B 已加载到内存'), findsOneWidget);
  });

  testWidgets('announces that Chinese input goes to English', (tester) async {
    withDownloadedModel();
    await startApp(tester);

    await tester.enterText(find.byType(TextField), '今天天气不错');
    await tester.pump();
    expect(find.text('检测到中文，将翻译成英语'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nice weather today');
    await tester.pump();
    expect(find.text('检测到中文，将翻译成英语'), findsNothing);
    expect(find.text('首次翻译需要先加载模型，会多等一会儿'), findsOneWidget);
  });

  testWidgets('switches to the chat page and streams a reply', (tester) async {
    withDownloadedModel();
    await startApp(tester);

    await tester.tap(find.text('对话'));
    await settle(tester);
    expect(find.text('和本地模型聊两句'), findsOneWidget);

    await tester.tap(find.text('推荐三本科幻小说'));
    await tester.pump();
    expect(engine.loads, 1);
    expect(find.text('推荐三本科幻小说'), findsOneWidget);

    engine.emit('《三体》');
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.textContaining('《三体》'), findsOneWidget);

    engine.finish();
    await settle(tester);
    expect(find.text('《三体》'), findsOneWidget);
    expect(find.text('新对话'), findsOneWidget);

    // Back on the first page, the earlier draft is still there.
    await tester.tap(find.text('翻译'));
    await settle(tester);
    expect(find.text('原文'), findsOneWidget);
  });

  testWidgets('switches the theme from the app bar', (tester) async {
    await startApp(tester);

    await tester.tap(find.byIcon(Icons.brightness_auto_rounded));
    await settle(tester);
    await tester.tap(find.text('深色'));
    await settle(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('moves the pages to a rail on a wide window', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await startApp(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
