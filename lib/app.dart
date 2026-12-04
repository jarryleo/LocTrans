import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';

import 'app_services.dart';
import 'core/app_language.dart';
import 'core/page_navigation.dart';
import 'l10n/app_localizations.dart';
import 'pages/chat_page.dart';
import 'pages/settings_page.dart';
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
        // A null locale follows the device; the generated list decides which
        // language each device setting resolves to.
        locale: widget.services.settings.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: resolveAppLocale,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: widget.services.settings.themeMode,
        home: HomeShell(services: widget.services),
      ),
    );
  }
}

/// The pages behind a navigation bar, or a rail on wide screens.
///
/// The current page lives in [PageNavigation] so a page can send the user to
/// another one, such as the model banner pointing at settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services});

  final AppServices services;

  /// Window width from which the destinations move to a rail at the side.
  static const double railBreakpoint = 760;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  Widget build(BuildContext context) {
    final pages = widget.services.pages;
    return ListenableBuilder(
      listenable: pages,
      builder: (context, _) => _buildShell(context, pages),
    );
  }

  Widget _buildShell(BuildContext context, PageNavigation pages) {
    final wide = MediaQuery.sizeOf(context).width >= HomeShell.railBreakpoint;
    final services = widget.services;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const _Brand()),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              selectedIndex: pages.page,
              onDestinationSelected: pages.show,
              labelType: NavigationRailLabelType.all,
              leading: const SizedBox(height: 8),
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.translate_rounded),
                  label: Text(l10n.navTranslate),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: const Icon(Icons.chat_bubble_rounded),
                  label: Text(l10n.navChat),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: Text(l10n.navSettings),
                ),
              ],
            ),
            const VerticalDivider(),
          ],
          // Every page stays alive, so a draft or a conversation survives
          // switching between them.
          Expanded(
            child: IndexedStack(
              index: pages.page,
              children: [
                TranslatePage(key: const ValueKey('translate'), services: services),
                ChatPage(key: const ValueKey('chat'), services: services),
                SettingsPage(key: const ValueKey('settings'), services: services),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: pages.page,
              onDestinationSelected: pages.show,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.translate_rounded),
                  label: l10n.navTranslate,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: const Icon(Icons.chat_bubble_rounded),
                  label: l10n.navChat,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: l10n.navSettings,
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

