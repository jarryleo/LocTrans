import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/app.dart';
import 'package:loctrans/app_services.dart';
import 'package:loctrans/core/app_language.dart';
import 'package:loctrans/core/load_mode.dart';
import 'package:loctrans/core/model_service.dart';
import 'package:loctrans/core/model_spec.dart';
import 'package:loctrans/core/page_navigation.dart';
import 'package:loctrans/core/settings_controller.dart';
import 'package:loctrans/pages/chat_page.dart';
import 'package:loctrans/pages/settings_page.dart';
import 'package:loctrans/pages/translate_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// Lets animations settle and queued work run.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Lets a finished stream deliver its close event, then rebuilds the pages.
///
/// The close travels through real asynchronous work, which a pumped frame
/// alone does not run in a widget test.
Future<void> finishGeneration(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await settle(tester);
}

/// Lets the page pick up new text and the reveal show it.
///
/// The page rebuilds after the controller's throttle, then the reveal redraws
/// over the next couple of frames.
Future<void> reveal(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 40));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

/// Gives the test window a phone-shaped but tall viewport, so the bottom
/// navigation bar is used and a settings page fits without scrolling.
void useTallWindow(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The destination in the navigation bar with [label].
Finder navDestination(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Text inside the translate page, which is the page shown at startup.
///
/// Every page stays alive in the shell, so a plain text finder would also
/// match the same label on a hidden page.
Finder onTranslate(Finder finder) =>
    find.descendant(of: find.byType(TranslatePage), matching: finder);

Finder onSettings(Finder finder) =>
    find.descendant(of: find.byType(SettingsPage), matching: finder);

Finder onChat(Finder finder) => find.descendant(of: find.byType(ChatPage), matching: finder);

/// The settings card of the model named [name], which holds its own buttons.
Finder modelCard(String name) =>
    find.ancestor(of: onSettings(find.text(name)), matching: find.byType(Card));

/// Scrolls [finder] into view, then taps it. Settings lists every model, and
/// the card being tested may sit below the fold.
Future<void> tapInSettings(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Finds the translate button by its label, wherever the page lays it out.
Finder translateButton() =>
    find.ancestor(of: onTranslate(find.text('翻译')), matching: find.bySubtype<FilledButton>());

void main() {
  final spec = ModelCatalog.qwen3_5_0_8b;

  late FakeEngine engine;
  late FakeDownloadManager manager;
  late AppServices services;

  setUp(() async {
    // The tests read the interface in Chinese; the app otherwise follows the
    // device language, which is English in the test binding.
    SharedPreferences.setMockInitialValues({'appLanguage': 'zh'});
    engine = FakeEngine();
    manager = FakeDownloadManager();
    services = AppServices(
      settings: SettingsController(await SharedPreferences.getInstance())..load(),
      model: ModelService(engine: engine, spec: spec, downloadManager: manager),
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
    manager.entry = FakeDownloadManager.entryFor(spec.source);
  }

  testWidgets('sends the user to settings to download, then translates', (tester) async {
    useTallWindow(tester);
    await startApp(tester);

    expect(onTranslate(find.text('还没有可用的模型')), findsOneWidget);
    expect(onTranslate(find.textContaining('507.8 MB')), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(translateButton()).onPressed, isNull);

    await tester.tap(onTranslate(find.text('去设置')));
    await settle(tester);
    expect(onSettings(find.text('本地模型')), findsOneWidget);
    // Every catalog entry is offered, so a new model needs no page changes.
    for (final spec in ModelCatalog.models) {
      expect(modelCard(spec.displayName), findsOneWidget, reason: spec.id);
    }
    // The smallest download is listed first, the largest last.
    final smallest = tester.getTopLeft(modelCard(ModelCatalog.bySize.first.displayName)).dy;
    final largest = tester.getTopLeft(modelCard(ModelCatalog.bySize.last.displayName)).dy;
    expect(smallest, lessThan(largest));

    final qwenCard = modelCard('Qwen3.5-0.8B');
    await tapInSettings(tester, find.descendant(of: qwenCard, matching: find.text('下载')));
    await settle(tester);

    expect(services.model.phase, ModelPhase.available);
    expect(onSettings(find.text('已下载，首次使用时加载到内存')), findsOneWidget);
    // A downloaded model offers no download button of its own.
    expect(find.descendant(of: qwenCard, matching: find.text('下载')), findsNothing);

    await tester.tap(navDestination('翻译'));
    await settle(tester);
    expect(onTranslate(find.text('Qwen3.5-0.8B 已下载，点击翻译时才会加载到内存')), findsOneWidget);
    expect(engine.loads, 0);

    await tester.enterText(onTranslate(find.byType(TextField)), 'Hello');
    await tester.pump();
    await tester.tap(translateButton());
    await tester.pump();
    expect(engine.loads, 1);
    expect(onTranslate(find.text('停止')), findsOneWidget);

    engine.emit('你好');
    await reveal(tester);
    expect(onTranslate(find.textContaining('你好')), findsOneWidget);

    engine.finish();
    await finishGeneration(tester);
    expect(onTranslate(find.text('你好')), findsOneWidget);
    expect(onTranslate(find.text('Qwen3.5-0.8B 已加载到内存')), findsOneWidget);
  });

  testWidgets('switches models from settings and remembers the choice', (tester) async {
    useTallWindow(tester);
    withDownloadedModel();
    await startApp(tester);

    await tester.tap(navDestination('设置'));
    await settle(tester);
    expect(onSettings(find.text('使用中')), findsOneWidget);

    final secondCard = modelCard('MiniCPM5-1B');
    await tapInSettings(tester, find.descendant(of: secondCard, matching: find.text('切换')));
    await settle(tester);

    expect(services.model.model.id, ModelCatalog.minicpm5_1b.id);
    expect(services.settings.modelId, ModelCatalog.minicpm5_1b.id);
    expect(services.model.phase, ModelPhase.missing);
    expect(onSettings(find.text('使用中')), findsOneWidget);
    expect(onSettings(find.text('尚未下载')), findsOneWidget);
  });

  testWidgets('announces that Chinese input goes to English', (tester) async {
    useTallWindow(tester);
    withDownloadedModel();
    await startApp(tester);

    await tester.enterText(onTranslate(find.byType(TextField)), '今天天气不错');
    await tester.pump();
    expect(onTranslate(find.text('检测到中文，将翻译成英语')), findsOneWidget);

    await tester.enterText(onTranslate(find.byType(TextField)), 'Nice weather today');
    await tester.pump();
    expect(onTranslate(find.text('检测到中文，将翻译成英语')), findsNothing);
    expect(onTranslate(find.text('首次翻译需要先加载模型，会多等一会儿')), findsOneWidget);
  });

  testWidgets('switches to the chat page and streams a reply', (tester) async {
    useTallWindow(tester);
    withDownloadedModel();
    await startApp(tester);

    await tester.tap(navDestination('对话'));
    await settle(tester);
    expect(find.text('和本地模型聊两句'), findsOneWidget);

    await tester.tap(find.text('推荐三本科幻小说'));
    await tester.pump();
    expect(engine.loads, 1);
    expect(find.text('推荐三本科幻小说'), findsOneWidget);

    engine.emit('《三体》');
    await reveal(tester);
    expect(find.textContaining('《三体》'), findsOneWidget);

    engine.finish();
    await finishGeneration(tester);
    expect(find.text('《三体》'), findsOneWidget);
    expect(find.text('新对话'), findsOneWidget);

    // Back on the first page, the earlier draft is still there.
    await tester.tap(navDestination('翻译'));
    await settle(tester);
    expect(onTranslate(find.text('原文')), findsOneWidget);
  });

  testWidgets('keeps the chat input text centred in its composer', (tester) async {
    useTallWindow(tester);
    withDownloadedModel();
    await startApp(tester);

    await tester.tap(navDestination('对话'));
    await settle(tester);

    final field = onChat(find.byType(TextField));
    final text = find.descendant(of: field, matching: find.byType(EditableText));

    /// Distance from the text to the pill's top edge minus the same distance
    /// to its bottom edge. Zero means it sits in the middle.
    double offCentre() {
      final pill = tester.getRect(find.ancestor(of: field, matching: find.byType(Material)).first);
      final rect = tester.getRect(text);
      return (rect.top - pill.top) - (pill.bottom - rect.bottom);
    }

    expect(offCentre(), closeTo(0, 2), reason: 'empty field, hint only');

    await tester.enterText(field, '你好');
    await settle(tester);
    expect(offCentre(), closeTo(0, 2), reason: 'one line of text');

    await tester.enterText(field, '第一行\n第二行\n第三行');
    await settle(tester);
    expect(offCentre(), closeTo(0, 2), reason: 'three lines of text');
  });

  testWidgets('switches the theme from the settings page', (tester) async {
    useTallWindow(tester);
    await startApp(tester);

    await tester.tap(navDestination('设置'));
    await settle(tester);
    await tester.tap(onSettings(find.text('深色')));
    await settle(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(services.settings.themeMode, ThemeMode.dark);
  });

  testWidgets('switches the model loading plan from settings and remembers it', (tester) async {
    useTallWindow(tester);
    await startApp(tester);

    await tester.tap(navDestination('设置'));
    await settle(tester);
    expect(onSettings(find.text('模型加载')), findsOneWidget);
    expect(onSettings(find.text('自动（推荐）')), findsOneWidget);
    // The probe found no card, so it recommends the CPU and says why.
    expect(onSettings(find.text('未检测到可用的显卡加速。')), findsOneWidget);
    expect(onSettings(find.text('建议：仅 CPU')), findsOneWidget);

    await tapInSettings(tester, onSettings(find.text('仅 CPU')));
    await settle(tester);

    expect(services.settings.loadMode, LoadMode.cpu);
    expect(services.model.loadMode, LoadMode.cpu);
    expect((await SharedPreferences.getInstance()).getString('loadMode'), 'cpu');
  });

  testWidgets('switches the interface language from settings and remembers it', (tester) async {
    useTallWindow(tester);
    await startApp(tester);

    await tester.tap(navDestination('设置'));
    await settle(tester);
    expect(onSettings(find.text('简体中文')), findsOneWidget);

    await tester.tap(onSettings(find.byIcon(Icons.language_rounded)));
    await settle(tester);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await settle(tester);

    expect(services.settings.appLanguage, AppLanguage.english);
    expect((await SharedPreferences.getInstance()).getString('appLanguage'), 'en');
    // The whole interface, navigation included, follows the choice.
    expect(navDestination('Settings'), findsOneWidget);
    expect(onSettings(find.text('Language')), findsOneWidget);
  });

  testWidgets('lays out every language without overflowing', (tester) async {
    useTallWindow(tester);
    withDownloadedModel();
    await startApp(tester);

    for (final language in AppLanguage.values) {
      services.settings.appLanguage = language;
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'translate page, ${language.name}');

      services.pages.show(PageNavigation.chat);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'chat page, ${language.name}');

      services.pages.show(PageNavigation.settings);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'settings page, ${language.name}');

      services.pages.show(PageNavigation.translate);
      await settle(tester);
    }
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
