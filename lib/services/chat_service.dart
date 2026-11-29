import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/chat.dart';
import '../models/item.dart';

/// Chats with item owners. In-memory with simulated replies for now;
/// feat/messaging moves it to Supabase (Conversation/Message models).
class ChatService extends ChangeNotifier {
  final Map<String, Chat> chats = {};

  Chat chatFor(Item i) => chats.putIfAbsent(i.id, () => Chat(i));

  /// Creates the chat (if new) and notifies, so the Messages tab lists it right away.
  /// Call from event handlers, not from build().
  void openChat(Item i) {
    if (chats.containsKey(i.id)) return;
    chatFor(i);
    notifyListeners();
  }

  void sendMessage(Chat c, String text) {
    c.msgs.add(Msg(text, true));
    notifyListeners();
    if (!simulateReplies) return;
    Future.delayed(const Duration(seconds: 1), () {
      c.msgs.add(Msg("Hi! It's still available. Let's pick a spot on campus.", false, simulated: true));
      notifyListeners();
    });
  }

  void proposeMeetup(Chat c, String details) {
    c.meetup = details;
    c.agreed = false;
    c.msgs.add(Msg('Meetup proposed: $details', true));
    notifyListeners();
  }

  void markMeetupAgreed(Chat c) {
    c.agreed = true;
    notifyListeners();
  }
}

final chatService = ChatService();
