import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:retailos_app/core/network/api_client.dart';
import 'package:retailos_app/screens/assistant/assistant_chat_panel.dart';
import 'package:retailos_app/services/assistant_service.dart';
import 'package:retailos_app/services/auth_service.dart';
import 'package:retailos_app/services/auth_session_service.dart';
import 'package:retailos_app/services/chat_provider.dart';
import 'package:retailos_app/services/onboarding_service.dart';
import 'package:retailos_app/services/token_storage.dart';
import 'package:retailos_app/widgets/ai_assistant_overlay.dart';

import 'chat_provider_test.dart' show FakeAssistantBackend;
import 'fake_backend.dart';

/// Regression suite for the assistant overlay bugs reported from a
/// real run: "No Overlay widget found" (Tooltip) and "BOTTOM
/// OVERFLOWED BY 199527 PIXELS" when opening the chat panel.
///
/// The harness reproduces the real app structure exactly:
/// AiAssistantOverlay mounted in MaterialApp.builder (ABOVE the
/// Navigator's Overlay), with an authenticated session. The fake
/// backend's chat reply is "Step 1: Open the Products tab. Step 2:
/// Tap Add Product." (see FakeAssistantBackend).

Future<({AuthSessionService session, ChatProvider chat})> _signedInChat() async {
  final fake = FakeBackend()..hasBusiness = true;
  final storage = InMemoryTokenStorage();
  final authApi = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
  final session = AuthSessionService(
    AuthService(authApi, storage),
    OnboardingService(authApi),
  );
  await session.signIn(email: 'harish@retailos.in', password: 'password123');

  final assistant = FakeAssistantBackend();
  final assistantApi = ApiClient(
    httpClient: assistant.client,
    baseUrl: 'http://test',
  );
  assistantApi.accessTokenProvider = storage.readAccessToken;
  final chat = ChatProvider(AssistantService(assistantApi), session);
  return (session: session, chat: chat);
}

Widget _app(AuthSessionService session, ChatProvider chat,
    {VoidCallback? onUnderlyingTap}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthSessionService>.value(value: session),
      ChangeNotifierProvider<ChatProvider>.value(value: chat),
    ],
    child: MaterialApp(
      builder: (context, child) =>
          AiAssistantOverlay(child: child ?? const SizedBox.shrink()),
      home: Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: onUnderlyingTap,
            child: const Text('Dashboard'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('panel opens without Overlay/Material/overflow errors (wide)',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final rig = await _signedInChat();
    expect(rig.session.status, SessionStatus.authenticated);

    await tester.pumpWidget(_app(rig.session, rig.chat));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.smart_toy_rounded), findsWidgets);

    rig.chat.openChat();
    await tester.pumpAndSettle();

    expect(find.text('RetailOS AI Assistant'), findsOneWidget);
    expect(find.byType(AssistantChatPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('panel opens clean on a small mobile size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final rig = await _signedInChat();
    await tester.pumpWidget(_app(rig.session, rig.chat));
    await tester.pumpAndSettle();

    rig.chat.openChat();
    await tester.pumpAndSettle();

    expect(find.text('RetailOS AI Assistant'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap button opens, message round-trips, close preserves history',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var underlyingTaps = 0;
    final rig = await _signedInChat();
    await tester.pumpWidget(
      _app(rig.session, rig.chat, onUnderlyingTap: () => underlyingTaps++),
    );
    await tester.pumpAndSettle();

    // The overlay layer must not block the app underneath.
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(underlyingTaps, 1);

    // Open by tapping the floating button itself.
    await tester.tap(find.byIcon(Icons.smart_toy_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('RetailOS AI Assistant'), findsOneWidget);

    // Send a message; the fake backend replies deterministically.
    await tester.enterText(
      find.byType(TextField),
      'How do I add a new product?',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(rig.chat.messages.length, 3); // greeting + question + reply
    expect(find.textContaining('Tap Add Product'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Close via the header button; reopening keeps the conversation.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('RetailOS AI Assistant'), findsNothing);

    rig.chat.openChat();
    await tester.pumpAndSettle();
    expect(find.textContaining('Tap Add Product'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
