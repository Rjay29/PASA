class Message {
  final String id, conversationId, senderId, body;
  final DateTime? createdAt;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    this.createdAt,
  });

  factory Message.fromMap(Map<String, dynamic> m) => Message(
        id: m['id'] as String,
        conversationId: m['conversation_id'] as String,
        senderId: m['sender_id'] as String,
        body: m['body'] as String,
        createdAt: DateTime.tryParse('${m['created_at'] ?? ''}'),
      );

  /// id and created_at are left out because the database fills them in.
  Map<String, dynamic> toMap() => {
        'conversation_id': conversationId,
        'sender_id': senderId,
        'body': body,
      };
}
