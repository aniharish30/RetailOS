import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:retailos_app/core/network/api_client.dart';
import 'package:retailos_app/models/chat_message.dart';
import 'package:retailos_app/services/assistant_service.dart';
import 'package:retailos_app/services/auth_service.dart';
import 'package:retailos_app/services/auth_session_service.dart';
import 'package:retailos_app/services/chat_provider.dart';
import 'package:retailos_app/services/onboarding_service.dart';
import 'package:retailos_app/services/token_storage.dart';

import 'fake_backend.dart';

/// Fake assistant backend on top of the shared FakeBackend routes:
/// the assistant endpoints are handled here, everything else is
/// delegated to FakeBackend's client handler via a routing handler.
class FakeAssistantBackend {
  bool online = true;
  bool available = true;
  String? lastBusinessHeader;
  String? lastScreen;
  final List<String> receivedMessages = [];
  final List<List<dynamic>> receivedHistories = [];

  http.Client get client => MockClient(_handle);

  Future<http.Response> _handle(http.BaseRequest request) async {
    if (!online) {
      throw http.ClientException('Connection failed', request.url);
    }

    final req = request as http.Request;
    final path = req.url.path;

    if (path == '/api/v1/assistant/status') {
      lastBusinessHeader = req.headers['x-business-id'];
      return http.Response(
        jsonEncode({'success': true, 'data': {'available': available}}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    if (path == '/api/v1/assistant/chat') {
      lastBusinessHeader = req.headers['x-business-id'];
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      lastScreen = body['screen']?.toString();
      receivedMessages.add(body['message'].toString());
      receivedHistories.add((body['history'] as List?) ?? const []);
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'reply': 'Step 1: Open the Products tab. Step 2: Tap Add Product.',
            'usedTools': <String>[],
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    return http.Response(
      jsonEncode({'success': false, 'error': 'Not Found', 'message': 'nope'}),
      404,
      headers: {'content-type': 'application/json'},
    );
  }
}

/// Builds a signed-in, onboarded session over FakeBackend, then a
/// ChatProvider whose AssistantService talks to the fake assistant API.
Future<ChatProvider> makeSignedInChat(FakeAssistantBackend assistant) async {
  final fake = FakeBackend()..hasBusiness = true;
  final storage = InMemoryTokenStorage();
  final authApi = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
  final auth = AuthService(authApi, storage);
  final session = AuthSessionService(auth, OnboardingService(authApi));
  await session.signIn(email: 'harish@retailos.in', password: 'password123');

  final assistantApi = ApiClient(
    httpClient: assistant.client,
    baseUrl: 'http://test',
  );
  // Wire token access the same way AuthService does in production.
  assistantApi.accessTokenProvider = storage.readAccessToken;

  return ChatProvider(AssistantService(assistantApi), session);
}

void main() {
  group('ChatProvider', () {
    test('starts with the greeting and dashboard suggestions', () {
      final assistant = FakeAssistantBackend();
      final fake = FakeBackend();
      final storage = InMemoryTokenStorage();
      final api = ApiClient(httpClient: fake.client, baseUrl: 'http://test');
      final session = AuthSessionService(
        AuthService(api, storage),
        OnboardingService(api),
      );
      final chat = ChatProvider(AssistantService(api), session);

      expect(chat.messages.length, 1);
      expect(chat.messages.first.text, contains('RetailOS AI Assistant'));
      expect(chat.suggestions, contains("How can I check today's sales?"));
      expect(assistant.receivedMessages, isEmpty);
    });

    test('suggestions follow the current screen', () async {
      final chat = await makeSignedInChat(FakeAssistantBackend());

      chat.setCurrentScreen('pos');
      expect(chat.suggestions, contains('How do I scan a barcode?'));

      chat.setCurrentScreen('settings');
      expect(chat.suggestions, contains('How can I add a new branch?'));
    });

    test('sendMessage appends the reply and sends tenant + screen context',
        () async {
      final assistant = FakeAssistantBackend();
      final chat = await makeSignedInChat(assistant);
      chat.setCurrentScreen('products');

      await chat.sendMessage('How do I add a new product?');

      expect(chat.messages.length, 3); // greeting + user + reply
      expect(chat.messages[1].isUser, isTrue);
      expect(chat.messages[2].text, contains('Add Product'));
      expect(chat.isSending, isFalse);
      // Tenant header must be the signed-in business id from the session.
      expect(assistant.lastBusinessHeader, 'biz-1');
      expect(assistant.lastScreen, 'products');
    });

    test('availability check reflects the backend status endpoint',
        () async {
      final assistant = FakeAssistantBackend()..available = true;
      final chat = await makeSignedInChat(assistant);

      await chat.checkAvailability();
      expect(chat.isAvailable, isTrue);

      assistant.available = false;
      await chat.checkAvailability();
      expect(chat.isAvailable, isFalse);
    });

    test('failed message is marked failed and retry succeeds', () async {
      final assistant = FakeAssistantBackend();
      final chat = await makeSignedInChat(assistant);

      assistant.online = false;
      await chat.sendMessage('How do I add a new product?');

      final failed = chat.messages.firstWhere(
        (m) => m.isUser && m.status == ChatMessageStatus.failed,
      );
      expect(chat.isAvailable, isFalse);

      assistant.online = true;
      await chat.retryMessage(failed);

      expect(
        chat.messages.where((m) => m.status == ChatMessageStatus.failed),
        isEmpty,
      );
      expect(chat.messages.last.text, contains('Add Product'));
      expect(assistant.receivedMessages, contains('How do I add a new product?'));
    });

    test('error bubbles and failed messages are excluded from sent history', () async {
      final assistant = FakeAssistantBackend();
      final chat = await makeSignedInChat(assistant);

      // First send fails while offline: creates a failed user message
      // and a local error bubble.
      assistant.online = false;
      await chat.sendMessage('First question that fails');
      expect(
        chat.messages.any((m) => m.isError),
        isTrue,
        reason: 'an error bubble should exist locally',
      );

      // Second send succeeds; the history sent with it must contain
      // neither the error bubble text nor the failed question.
      assistant.online = true;
      await chat.sendMessage('How do I add a new product?');

      final history = assistant.receivedHistories.last;
      final contents = history
          .map((h) => (h as Map)['content'].toString())
          .toList();
      expect(contents.any((c) => c.contains('Cannot reach')), isFalse);
      expect(contents, isNot(contains('First question that fails')));
      // The greeting is legitimate history and stays.
      expect(contents.any((c) => c.contains('RetailOS AI Assistant')), isTrue);
    });

    test('clearChat resets the conversation to the greeting', () async {
      final chat = await makeSignedInChat(FakeAssistantBackend());
      await chat.sendMessage('How do I add a new product?');
      expect(chat.messages.length, greaterThan(1));

      chat.clearChat();

      expect(chat.messages.length, 1);
      expect(chat.messages.first.text, contains('RetailOS AI Assistant'));
    });

    test('panel open/close state toggles without losing messages', () async {
      final chat = await makeSignedInChat(FakeAssistantBackend());
      await chat.sendMessage('How do I add a new product?');
      final count = chat.messages.length;

      chat.openChat();
      expect(chat.isOpen, isTrue);
      chat.closeChat();
      expect(chat.isOpen, isFalse);
      expect(chat.messages.length, count);
    });
  });
}
