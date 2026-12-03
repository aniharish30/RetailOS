/// One message in the RetailOS AI Assistant conversation.
enum ChatMessageStatus {
  /// Delivered / answered normally.
  sent,

  /// The user's message whose reply request failed — can be retried.
  failed,
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final ChatMessageStatus status;
  final DateTime createdAt;

  /// True for locally generated error bubbles ("could not reach the
  /// server", ...). These are UI notices, NOT assistant replies: they
  /// must never be sent back to the backend as conversation history,
  /// otherwise the model can repeat old error text as if it were an
  /// answer.
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.status = ChatMessageStatus.sent,
    this.isError = false,
    required this.createdAt,
  });

  ChatMessage copyWith({ChatMessageStatus? status}) {
    return ChatMessage(
      id: id,
      text: text,
      isUser: isUser,
      status: status ?? this.status,
      isError: isError,
      createdAt: createdAt,
    );
  }

  /// Shape used when sending conversation history to the backend.
  Map<String, dynamic> toHistoryJson() {
    return {
      'role': isUser ? 'user' : 'assistant',
      'content': text,
    };
  }
}
