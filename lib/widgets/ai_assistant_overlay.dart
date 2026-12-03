import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../screens/assistant/assistant_chat_panel.dart';
import '../services/auth_session_service.dart';
import '../services/chat_provider.dart';

/// App-level overlay for the RetailOS AI Assistant.
///
/// Mounted once in MaterialApp.builder, so the floating button and the
/// chat panel float above every route. It renders only for signed-in
/// users with a business (SessionStatus.authenticated) — never on the
/// splash, welcome, login, register or onboarding screens.
///
/// Why the assistant UI lives in its own [Overlay]:
/// MaterialApp.builder sits ABOVE the Navigator, so widgets placed
/// there have no Overlay ancestor — but Tooltip (used by the panel's
/// header buttons) requires one, and without it the tooltip also
/// corrupts layout (huge phantom sizes → RenderFlex overflows). The
/// assistant therefore gets one dedicated Overlay layer, which is the
/// standard way to host floating UI at builder level. The app itself
/// keeps its own Navigator overlay untouched — nothing is nested
/// inside anything else's overlay.
///
/// Layout:
/// - The button sits bottom-right, raised above the MainShell bottom
///   navigation bar so it never covers POS or navigation actions.
/// - The panel is a large bottom sheet on narrow (mobile) screens and
///   a floating card on wider (tablet/web) screens, always capped to
///   the available space (including the on-screen keyboard inset).
/// - Closing/minimizing keeps the conversation: state lives in
///   ChatProvider above the app, not in this widget.
class AiAssistantOverlay extends StatelessWidget {
  final Widget child;

  const AiAssistantOverlay({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthSessionService session;
    final ChatProvider chat;
    try {
      session = context.watch<AuthSessionService>();
      chat = context.watch<ChatProvider>();
    } catch (_) {
      // No providers in scope (e.g. the app shell pumped standalone in
      // a widget test): render the app without the assistant.
      return child;
    }

    if (session.status != SessionStatus.authenticated) {
      return child;
    }

    return Stack(
      children: [
        child,
        // Full-screen layer hosting the assistant's own Overlay. Only
        // the button/panel areas are hit-testable; the rest of the
        // layer lets touches pass through to the app below.
        Positioned.fill(
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (overlayContext) => _AssistantLayer(chat: chat),
              ),
            ],
          ),
        ),

      ],
    );
  }
}

class _AssistantLayer extends StatelessWidget {
  final ChatProvider chat;

  const _AssistantLayer({required this.chat});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isWide = media.size.width >= 700;
    final keyboardInset = media.viewInsets.bottom;

    // Available height excludes the keyboard so the panel (and its
    // input field) is never pushed off-screen or overflowed by it.
    final availableHeight = media.size.height - keyboardInset;

    final double panelWidth;
    final double panelHeight;
    if (isWide) {
      panelWidth = 392;
      panelHeight = math.min(560, availableHeight - 32);
    } else {
      panelWidth = media.size.width - 20;
      panelHeight = math.min(availableHeight * 0.72, availableHeight - 20);
    }

    // Material ancestor: at builder level there is no Scaffold above
    // this layer, and the panel's chips, buttons and text field all
    // require a Material widget ancestor. A transparent Material
    // provides it without changing the panel's own design.
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          if (!chat.isOpen)
            Positioned(
              right: 16,
              bottom: 92 + keyboardInset,
              child: _AssistantButton(
                available: chat.isAvailable,
                onTap: chat.openChat,
              ),
            ),
          if (chat.isOpen)
            Positioned(
              right: isWide ? 20 : 10,
              bottom: (isWide ? 20 : 10) + keyboardInset,
              child: SizedBox(
                width: panelWidth,
                height: panelHeight,
                child: const AssistantChatPanel(),
              ),
            ),
        ],
      ),
    );
  }
}

class _AssistantButton extends StatelessWidget {
  final bool? available;
  final VoidCallback onTap;

  const _AssistantButton({required this.available, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Center(
                child: Icon(
                  Icons.smart_toy_rounded,
                  color: Color(0xFF101312),
                  size: 26,
                ),
              ),
              if (available != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: available! ? const Color(0xFF101312) : AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
