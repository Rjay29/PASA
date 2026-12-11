import 'conversation.dart';
import 'item.dart';
import 'message.dart';

class ChatThread {
  final Conversation conversation;
  final Item item;
  final String otherName;
  final Message? last;

  const ChatThread({
    required this.conversation,
    required this.item,
    required this.otherName,
    this.last,
  });

  DateTime? get activity => last?.createdAt ?? conversation.updatedAt ?? conversation.createdAt;
}