import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/chat.dart';
import '../models/item.dart';

/// Chats with item owners. Fake for now, with made-up replies.
/// The messaging branch moves this to Supabase.
class ChatService extends ChangeNotifier {
  final Map<String, Chat> chats = {};

  Chat chatFor(Item i) => chats.putIfAbsent(i.id, () => Chat(i));

  /// Tells the Messages tab right away so the new chat shows up.
  /// Don't call this from build(): it would redraw while drawing.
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
