import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/chat_message.dart';
import 'assistant_service.dart';
import 'auth_session_service.dart';

/// State for the RetailOS AI Assistant chat.
///
/// Provided above the app so the conversation is preserved while the
/// user navigates between screens. Owns: message history, panel
/// open/minimized state, typing state, availability status, the
/// current screen context (reported by MainShell) and the suggested
/// questions for that screen.
class ChatProvider extends ChangeNotifier {
  final AssistantService assistantService;
  final AuthSessionService session;

  ChatProvider(this.assistantService, this.session) {
    _resetMessages();
  }

  static const String greetingText =
      "Hello! I'm your RetailOS AI Assistant. 👋\n\n"
      'Have a question about your store? Ask me anything about billing, '
      'inventory, products, purchases or reports. I\'m here to help.';

  /// Suggested questions per screen key (set by MainShell tabs and
  /// matching the backend's accepted screen values).
  static const Map<String, List<String>> suggestionsByScreen = {
    'dashboard': [
      "How can I check today's sales?",
      'Which products are low in stock?',
      'How can I view monthly profit?',
    ],
    'pos': [
      'How do I generate an invoice?',
      'How do I scan a barcode?',
      'Why is my billing not syncing?',
      'How do I use offline billing?',
    ],
    'products': [
      'How do I add a new product?',
      'How do I scan a barcode?',
      'Why is my stock quantity incorrect?',
    ],
    'inventory': [
      'Which products are low in stock?',
      'Why is my stock quantity incorrect?',
      'How do I record a purchase?',
    ],
    'purchases': [
      'How do I record a purchase?',
      'What were my recent purchases?',
      'Why is my stock quantity incorrect?',
    ],
    'customers': [
      'How do I add a customer?',
      'Which customers have outstanding balances?',
    ],
    'reports': [
      'How can I view monthly profit?',
      "How can I check today's sales?",
      'Which products are low in stock?',
    ],
    'settings': [
      'How can I add a new branch?',
      'How do I create a staff account?',
      'How do I change my password?',
    ],
  };

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isOpen = false;
  bool get isOpen => _isOpen;

  bool _isSending = false;
  bool get isSending => _isSending;

  /// null = not checked yet, true = reachable, false = unavailable.
  bool? _isAvailable;
  bool? get isAvailable => _isAvailable;

  String _currentScreen = 'dashboard';
  String get currentScreen => _currentScreen;

  List<String> get suggestions =>
      suggestionsByScreen[_currentScreen] ?? suggestionsByScreen['dashboard']!;

  int _idCounter = 0;
  String _nextId() => 'msg-${++_idCounter}';

  void _resetMessages() {
    _messages
      ..clear()
      ..add(
        ChatMessage(
          id: _nextId(),
          text: greetingText,
          isUser: false,
          createdAt: DateTime.now(),
        ),
      );
  }

  /// Called by MainShell whenever the visible tab changes, so answers
  /// and suggestions match what the user is looking at.
  void setCurrentScreen(String screen) {
    if (_currentScreen == screen) return;
    _currentScreen = screen;
    notifyListeners();
  }

  void openChat() {
    _isOpen = true;
    notifyListeners();
    checkAvailability();
  }

  void closeChat() {
    _isOpen = false;
    notifyListeners();
  }

  void toggleChat() {
    if (_isOpen) {
      closeChat();
    } else {
      openChat();
    }
  }

  /// Checks the backend status endpoint for the signed-in business.
  Future<void> checkAvailability() async {
    final businessId = session.currentBusiness?.id;
    if (businessId == null) {
      _isAvailable = false;
      notifyListeners();
      return;
    }
    _isAvailable = await assistantService.checkAvailable(
      businessId: businessId,
    );
    notifyListeners();
  }

  void clearChat() {
    _resetMessages();
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isSending) return;

    final userMessage = ChatMessage(
      id: _nextId(),
      text: trimmed,
      isUser: true,
      createdAt: DateTime.now(),
    );
    _messages.add(userMessage);
    notifyListeners();

    await _requestReply(userMessage);
  }

  /// Re-sends a previously failed user message.
  Future<void> retryMessage(ChatMessage message) async {
    if (_isSending || message.status != ChatMessageStatus.failed) return;
    final index = _messages.indexWhere((m) => m.id == message.id);
    if (index == -1) return;

    _messages[index] = message.copyWith(status: ChatMessageStatus.sent);
    notifyListeners();

    await _requestReply(_messages[index]);
  }

  Future<void> _requestReply(ChatMessage userMessage) async {
    final businessId = session.currentBusiness?.id;
    if (businessId == null) {
      _markFailed(userMessage, 'No business is selected for this session.');
      return;
    }

    _isSending = true;
    notifyListeners();

    try {
      // History = everything before this user message, last 10 turns.
      // Error bubbles and failed user messages are excluded: they are
      // local UI state, not conversation, and sending old error text
      // to the model makes it repeat that text as an "answer".
      final history = _messages
          .where(
            (m) =>
                m.id != userMessage.id &&
                !m.isError &&
                m.status != ChatMessageStatus.failed,
          )
          .toList()
          .reversed
          .take(10)
          .toList()
          .reversed
          .toList();

      final reply = await assistantService.sendMessage(
        message: userMessage.text,
        businessId: businessId,
        branchId: session.currentBranch?.id,
        screen: _currentScreen,
        history: history,
      );

      _isAvailable = true;
      _messages.add(
        ChatMessage(
          id: _nextId(),
          text: reply,
          isUser: false,
          createdAt: DateTime.now(),
        ),
      );
    } on ApiException catch (e) {
      if (e.isNetworkError || e.statusCode == 503) {
        _isAvailable = false;
      }
      _markFailed(userMessage, e.message);
    } catch (_) {
      _markFailed(
        userMessage,
        'Something went wrong while contacting the assistant. Please try again.',
      );
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  void _markFailed(ChatMessage userMessage, String errorText) {
    final index = _messages.indexWhere((m) => m.id == userMessage.id);
    if (index != -1) {
      _messages[index] = userMessage.copyWith(
        status: ChatMessageStatus.failed,
      );
    }
    _messages.add(
      ChatMessage(
        id: _nextId(),
        text: errorText,
        isUser: false,
        isError: true,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}
