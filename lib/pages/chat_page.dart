import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../core/chat_controller.dart';
import '../core/chat_history.dart';
import '../l10n/app_localizations.dart';
import '../widgets/model_banner.dart';
import '../widgets/page_frame.dart';
import '../widgets/streaming_text.dart';
import '../widgets/thinking_dots.dart';

/// The second page: a plain conversation with the model.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.services});

  final AppServices services;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();

  /// Whether to keep following new content down the list. It turns off when
  /// the user scrolls up to read, and on again when they send a message.
  bool _stickToBottom = true;

  late final Listenable _changes;

  ChatController get _chat => widget.services.chat;

  @override
  void initState() {
    super.initState();
    _changes = Listenable.merge([_chat, widget.services.model, _input]);
    _scroll.addListener(_onScroll);
    _chat.addListener(_followBottomIfNeeded);
  }

  @override
  void dispose() {
    _chat.removeListener(_followBottomIfNeeded);
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients) _stickToBottom = _scroll.position.extentAfter < 120;
  }

  void _followBottomIfNeeded() {
    if (_stickToBottom) _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _send(String text) {
    if (text.trim().isEmpty || _chat.isGenerating || widget.services.model.isGenerating) {
      return;
    }
    _input.clear();
    _stickToBottom = true;
    _scrollToBottom();
    unawaited(_chat.send(text));
  }

  void _sendInput() => _send(_input.text);

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).actionCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // The banner card keeps the same measure as the conversation and
        // clears the window edges, since its rounded border needs air.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentColumn.maxContentWidth - 32,
              ),
              child: ModelBanner(
                model: widget.services.model,
                onManage: widget.services.pages.showSettings,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ContentColumn.maxContentWidth),
              child: ListenableBuilder(
                listenable: _changes,
                builder: (context, _) => _buildConversation(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConversation(BuildContext context) {
    final model = widget.services.model;
    final messages = _chat.messages;
    final generating = _chat.isGenerating;

    // The empty state scrolls, so a short screen with the keyboard up still
    // reaches every suggestion.
    final Widget conversation;
    if (messages.isEmpty) {
      conversation = SingleChildScrollView(child: _EmptyState(onSuggestion: _send));
    } else {
      conversation = LayoutBuilder(
        builder: (context, constraints) => ListView.builder(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          itemCount: messages.length,
          itemBuilder: (context, index) => _buildMessage(
            context,
            messages,
            index,
            maxWidth: constraints.maxWidth,
          ),
        ),
      );
    }

    return Column(
      children: [
        if (messages.isNotEmpty)
          _ChatHeader(enabled: !generating, onNewConversation: _chat.clear),
        Expanded(child: conversation),
        _Composer(
          controller: _input,
          focusNode: _focus,
          enabled: model.phase.canLoad,
          generating: generating,
          onSend: _sendInput,
          onStop: _chat.stop,
        ),
      ],
    );
  }

  Widget _buildMessage(BuildContext context, List<ChatMessage> messages, int index, {required double maxWidth}) {
    final message = messages[index];
    // The last reply is still on its way while this page has the model.
    final active =
        message.role == ChatRole.assistant &&
        !message.failed &&
        index == messages.length - 1 &&
        _chat.isGenerating;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _MessageBubble(
        key: ValueKey(message),
        message: message,
        active: active,
        maxWidth: maxWidth * 0.8,
        onCopy: _copy,
        onGrow: _followBottomIfNeeded,
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.enabled, required this.onNewConversation});

  final bool enabled;
  final VoidCallback onNewConversation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
      child: Row(
        children: [
          Text(
            l10n.chatTitle,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: enabled ? onNewConversation : null,
            icon: const Icon(Icons.restart_alt_rounded, size: 17),
            label: Text(l10n.actionNewChat),
          ),
        ],
      ),
    );
  }
}

/// What the page shows before the first message: a short explanation and a
/// few things to ask, since a blank box is the hardest prompt.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final suggestions = [
      l10n.chatSuggestion1,
      l10n.chatSuggestion2,
      l10n.chatSuggestion3,
      l10n.chatSuggestion4,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.tertiary],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.forum_rounded, size: 36, color: scheme.onPrimary),
          ),
          const SizedBox(height: 20),
          Text(l10n.chatEmptyTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            l10n.chatEmptySubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final suggestion in suggestions)
                ActionChip(
                  label: Text(suggestion),
                  avatar: const Icon(Icons.chat_bubble_outline_rounded, size: 15),
                  onPressed: () => onSuggestion(suggestion),
                  labelStyle: TextStyle(fontSize: 13.5, color: scheme.onSurface),
                  backgroundColor: theme.cardTheme.color,
                  side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
                  shape: const StadiumBorder(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    required this.active,
    required this.maxWidth,
    required this.onCopy,
    required this.onGrow,
  });

  final ChatMessage message;

  /// Whether the reply is still being produced.
  final bool active;
  final double maxWidth;
  final ValueChanged<String> onCopy;

  /// Called as the revealed text grows, so the list can keep the newest line
  /// in view.
  final VoidCallback onGrow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final fromUser = message.role == ChatRole.user;
    final failed = message.failed;
    final text = switch (message.failure) {
      ChatFailure.modelNotReady => l10n.chatNotReady,
      ChatFailure.emptyReply => l10n.chatEmptyReply,
      ChatFailure.none => message.text,
    };
    final background = failed
        ? scheme.errorContainer
        : fromUser
        ? scheme.primary
        : scheme.surfaceContainerHigh;
    final foreground = failed
        ? scheme.onErrorContainer
        : fromUser
        ? scheme.onPrimary
        : scheme.onSurface;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(fromUser ? 18 : 6),
      bottomRight: Radius.circular(fromUser ? 6 : 18),
    );

    final Widget content;
    if (text.isEmpty && active) {
      content = const ThinkingDots();
    } else {
      content = StreamingText(
        text: text,
        active: active,
        cursorColor: scheme.primary,
        cursorHeight: 19,
        onGrow: onGrow,
        style: TextStyle(
          fontSize: 15.5,
          height: 1.5,
          color: foreground,
          fontStyle: failed ? FontStyle.italic : null,
        ),
      );
    }

    // Desktop has no long press, so a click copies there instead.
    final desktop = switch (defaultTargetPlatform) {
      TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
      _ => false,
    };
    final canCopy = text.isNotEmpty && !active;

    Widget bubble = Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: canCopy && desktop ? () => onCopy(text) : null,
        onLongPress: canCopy && !desktop ? () => onCopy(text) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: content,
        ),
      ),
    );
    // Tooltips appear on hover on desktop only.
    if (desktop && canCopy) bubble = Tooltip(message: l10n.chatCopyTooltip, child: bubble);

    return Row(
      mainAxisAlignment: fromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!fromUser) ...[
          const _Avatar(icon: Icons.smart_toy_rounded, accent: true),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: bubble,
          ),
        ),
        if (fromUser) ...[
          const SizedBox(width: 10),
          const _Avatar(icon: Icons.person_rounded, accent: false),
        ],
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.icon, required this.accent});

  final IconData icon;

  /// Whether it shows the model, in the accent gradient, rather than the user.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent ? null : scheme.surfaceContainerHighest,
        gradient: accent
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.tertiary],
              )
            : null,
      ),
      child: Icon(icon, size: 16, color: accent ? scheme.onPrimary : scheme.onSurfaceVariant),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.generating,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Whether the model is in a state a message can be sent in.
  final bool enabled;

  /// Whether a reply is being produced.
  final bool generating;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final border = scheme.outlineVariant.withValues(alpha: 0.6);
    final style = theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface, height: 1.45);
    final canSend = enabled && !generating && controller.text.trim().isNotEmpty;
    final radius = BorderRadius.circular(26);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Material(
        color: theme.cardTheme.color,
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: border)),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _EnterToSend(
                controller: controller,
                onSend: onSend,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: style,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    hintText: l10n.chatInputHint,
                    // Same metrics as the typed text, so the hint sits on the
                    // same line and the field keeps one height.
                    hintStyle: style?.copyWith(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    isDense: true,
                    // Equal top and bottom padding keeps the single line
                    // centred; the composer row is bottom-aligned, so the
                    // padding also has to make the field as tall as the
                    // button beside it.
                    contentPadding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            Padding(
              // Vertical padding stays below the text field's own, so the
              // field sets the pill height and its text stays centred.
              padding: const EdgeInsets.fromLTRB(4, 5, 6, 5),
              child: generating
                  ? IconButton.filled(
                      tooltip: l10n.chatStopTooltip,
                      onPressed: onStop,
                      icon: const Icon(Icons.stop_rounded),
                    )
                  : IconButton.filled(
                      tooltip: l10n.actionSend,
                      onPressed: canSend ? onSend : null,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sends on Enter from a hardware keyboard, the way desktop chat apps do.
///
/// Shift+Enter still starts a new line. So does Enter that confirms an input
/// method's composition, which the user presses while typing Chinese.
class _EnterToSend extends StatelessWidget {
  const _EnterToSend({required this.controller, required this.onSend, required this.child});

  final TextEditingController controller;
  final VoidCallback onSend;
  final Widget child;

  static bool get _applies => switch (defaultTargetPlatform) {
    TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (!_applies ||
            event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.enter ||
            HardwareKeyboard.instance.isShiftPressed) {
          return KeyEventResult.ignored;
        }
        final composing = controller.value.composing;
        if (composing.isValid && !composing.isCollapsed) return KeyEventResult.ignored;
        onSend();
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}
