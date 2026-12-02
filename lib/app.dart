import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';

import 'app_services.dart';
import 'core/settings_controller.dart';
import 'pages/chat_page.dart';
import 'pages/translate_page.dart';
import 'theme.dart';

class LocTransApp extends StatefulWidget {
  const LocTransApp({super.key, required this.services});

  final AppServices services;

  @override
  State<LocTransApp> createState() => _LocTransAppState();
}

class _LocTransAppState extends State<LocTransApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Closing the last window does not dispose this state, so the model is
    // released from here instead.
    _lifecycle = AppLifecycleListener(onExitRequested: _releaseModelAndExit);
  }

  Future<AppExitResponse> _releaseModelAndExit() async {
    await widget.services.dispose();
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.services.settings,
      builder: (context, _) => MaterialApp(
        title: 'LocTrans',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: widget.services.settings.themeMode,
        home: HomeShell(services: widget.services),
      ),
    );
  }
}

/// The two pages behind a navigation bar, or a rail on wide screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services});

  final AppServices services;

  /// Window width from which the destinations move to a rail at the side.
  static const double railBreakpoint = 760;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= HomeShell.railBreakpoint;
    final services = widget.services;
    return Scaffold(
      appBar: AppBar(
        title: const _Brand(),
        actions: [_ThemeMenu(services.settings)],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              leading: const SizedBox(height: 8),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.translate_rounded),
                  label: Text('翻译'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(Icons.chat_bubble_rounded),
                  label: Text('对话'),
                ),
              ],
            ),
            const VerticalDivider(),
          ],
          // Both pages stay alive, so a draft or a conversation survives
          // switching between them.
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                TranslatePage(key: ValueKey('translate'), services: services),
                ChatPage(key: ValueKey('chat'), services: services),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.translate_rounded),
                  label: '翻译',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(Icons.chat_bubble_rounded),
                  label: '对话',
                ),
              ],
            ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [scheme.primary, scheme.tertiary],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.translate_rounded, size: 19, color: scheme.onPrimary),
        ),
        const SizedBox(width: 10),
        Text(
          'LocTrans',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: scheme.onSurface),
        ),
      ],
    );
  }
}

class _ThemeMenu extends StatelessWidget {
  const _ThemeMenu(this.settings);

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) => PopupMenuButton<ThemeMode>(
        tooltip: '外观',
        position: PopupMenuPosition.over,
        onSelected: (mode) => settings.themeMode = mode,
        itemBuilder: (context) => [
          _item(context, ThemeMode.system, Icons.brightness_auto_rounded, '跟随系统'),
          _item(context, ThemeMode.light, Icons.light_mode_rounded, '浅色'),
          _item(context, ThemeMode.dark, Icons.dark_mode_rounded, '深色'),
        ],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(_iconFor(settings.themeMode), color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }

  PopupMenuItem<ThemeMode> _item(BuildContext context, ThemeMode mode, IconData icon, String label) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          if (mode == settings.themeMode) Icon(Icons.check_rounded, size: 20, color: scheme.primary),
        ],
      ),
    );
  }

  static IconData _iconFor(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_rounded,
    ThemeMode.light => Icons.light_mode_rounded,
    ThemeMode.dark => Icons.dark_mode_rounded,
  };
}
