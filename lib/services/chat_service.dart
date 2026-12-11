import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_thread.dart';
import '../models/conversation.dart';
import '../models/item.dart';
import '../models/message.dart';
import 'auth_service.dart';
import 'items_service.dart' show LoadState, isNetworkError;

class ChatService extends ChangeNotifier {
  static const _itemSelect = '*, owner:profiles!items_owner_id_fkey(full_name, course, year_level, campus)';

  List<ChatThread> threads = [];
  LoadState state = LoadState.loading;
  String loadError = '';
  String? _loadedFor;
  RealtimeChannel? _channel;
  Timer? _refreshTimer;

  SupabaseClient get _db => Supabase.instance.client;

  String? get currentUserId => _db.auth.currentUser?.id;

  void start() {
    authService.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    final uid = authService.loggedIn ? currentUserId : null;
    if (uid == _loadedFor) return;
    _stopListening();
    if (uid == null) {
      _loadedFor = null;
      threads = [];
      state = LoadState.loading;
      notifyListeners();
      return;
    }
    load();
    _listen(uid);
  }

  void _listen(String uid) {
    _channel = _db
        .channel('messages-feed-$uid')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (_) => _refreshSoon(),
        )
        .subscribe();
  }

  void _stopListening() {
    _refreshTimer?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) unawaited(_db.removeChannel(channel));
  }

  void _refreshSoon() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 400), () => load(quiet: true));
  }

  Future<bool> load({bool quiet = false}) async {
    final uid = currentUserId;
    if (uid == null) return true;
    _loadedFor = uid;
    if (!quiet) {
      state = LoadState.loading;
      notifyListeners();
    }
    try {
      final rows = await _db.from('conversations').select().order('updated_at', ascending: false);
      final conversations = [for (final r in rows) Conversation.fromMap(r)];
      if (currentUserId != uid) return true;
      if (conversations.isEmpty) {
        threads = [];
        loadError = '';
        state = LoadState.ready;
        notifyListeners();
        return true;
      }
      final itemIds = {for (final c in conversations) c.itemId}.toList();
      final otherIds = {for (final c in conversations) c.otherUserId(uid)}.toList();
      final chatIds = [for (final c in conversations) c.id];
      final results = await Future.wait([
        _db.from('items').select(_itemSelect).inFilter('id', itemIds),
        _db.from('profiles').select('id, full_name').inFilter('id', otherIds),
        _db.from('messages').select().inFilter('conversation_id', chatIds).order('created_at', ascending: false).limit(500),
      ]);
      // Skip if the user logged out or switched accounts while this was loading.
      if (currentUserId != uid) return true;
      final items = [for (final r in results[0]) Item.fromMap(r, currentUserId: uid)];
      final names = {for (final r in results[1]) r['id'] as String: (r['full_name'] as String?) ?? ''};
      final messages = [for (final r in results[2]) Message.fromMap(r)];
      threads = buildThreads(uid: uid, conversations: conversations, items: items, names: names, messages: messages);
      loadError = '';
      state = LoadState.ready;
      notifyListeners();
      return true;
    } catch (e) {
      _log('Loading chats', e);
      // A background refresh that fails keeps showing the chats we already have.
      if (quiet && threads.isNotEmpty) return false;
      loadError = isNetworkError(e)
          ? "Couldn't load your messages. Check your internet and try again."
          : 'Something went wrong loading your messages. Please try again.';
      state = LoadState.failed;
      notifyListeners();
      return false;
    }
  }

  @visibleForTesting
  static List<ChatThread> buildThreads({
    required String uid,
    required List<Conversation> conversations,
    required List<Item> items,
    required Map<String, String> names,
    required List<Message> messages,
  }) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    final itemById = {for (final i in items) i.id: i};
    final lastByChat = <String, Message>{};
    for (final m in messages) {
      final current = lastByChat[m.conversationId];
      if (current == null || (m.createdAt ?? epoch).isAfter(current.createdAt ?? epoch)) {
        lastByChat[m.conversationId] = m;
      }
    }
    final out = <ChatThread>[];
    for (final c in conversations) {
      final item = itemById[c.itemId];
      if (item == null) continue;
      final last = lastByChat[c.id];
      if (last == null && c.buyerId != uid) continue;
      final name = names[c.otherUserId(uid)] ?? '';
      out.add(ChatThread(conversation: c, item: item, otherName: name.isEmpty ? 'Student' : name, last: last));
    }
    out.sort((a, b) => (b.activity ?? epoch).compareTo(a.activity ?? epoch));
    return out;
  }

  Future<({Conversation? conversation, String? error})> openConversation(Item item) async {
    final uid = currentUserId;
    if (uid == null) return (conversation: null, error: _loggedOut);
    final sellerId = item.ownerId;
    if (sellerId == null) return (conversation: null, error: "Couldn't find who posted this item.");
    if (sellerId == uid) return (conversation: null, error: "This is your own item, so there's nobody to message.");
    try {
      final existing = await _db.from('conversations').select().eq('item_id', item.id).eq('buyer_id', uid).maybeSingle();
      if (existing != null) return (conversation: Conversation.fromMap(existing), error: null);
      try {
        final row = await _db
            .from('conversations')
            .insert({'item_id': item.id, 'buyer_id': uid, 'seller_id': sellerId})
            .select()
            .single();
        _refreshSoon();
        return (conversation: Conversation.fromMap(row), error: null);
      } on PostgrestException catch (e) {
        // 23505 = already exists: a quick double tap made it first, so use that one.
        if (e.code != '23505') rethrow;
        final row = await _db.from('conversations').select().eq('item_id', item.id).eq('buyer_id', uid).single();
        return (conversation: Conversation.fromMap(row), error: null);
      }
    } catch (e) {
      _log('Opening chat', e);
      return (conversation: null, error: _say(e, 'open the chat'));
    }
  }

  Stream<List<Message>> watchMessages(String conversationId) => _db
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      .order('created_at', ascending: true)
      .map((rows) => [for (final r in rows) Message.fromMap(r)]);

  Stream<Conversation?> watchConversation(String conversationId) => _db
      .from('conversations')
      .stream(primaryKey: ['id'])
      .eq('id', conversationId)
      .map((rows) => rows.isEmpty ? null : Conversation.fromMap(rows.first));

  /// Returns the saved message (so it shows right away), or an error to show.
  Future<({Message? message, String? error})> sendMessage(String conversationId, String text) async {
    final uid = currentUserId;
    if (uid == null) return (message: null, error: _loggedOut);
    final body = text.trim();
    if (body.isEmpty) return (message: null, error: null);
    try {
      final row = await _db
          .from('messages')
          .insert({'conversation_id': conversationId, 'sender_id': uid, 'body': body})
          .select()
          .single();
      return (message: Message.fromMap(row), error: null);
    } catch (e) {
      _log('Sending message', e);
      return (message: null, error: _say(e, 'send your message'));
    }
  }

  Future<({Conversation? conversation, String? error})> proposeMeetup(Conversation c, String details) {
    final uid = currentUserId;
    if (uid == null) return Future.value((conversation: null, error: _loggedOut));
    return _updateChat(c.id, {'meetup': details, 'meetup_by': uid, 'meetup_agreed': false}, 'save the meetup');
  }

  Future<({Conversation? conversation, String? error})> agreeMeetup(Conversation c) =>
      _updateChat(c.id, {'meetup_agreed': true}, 'agree to the meetup');

  Future<({Conversation? conversation, String? error})> _updateChat(
    String id,
    Map<String, dynamic> changes,
    String what,
  ) async {
    try {
      final row = await _db.from('conversations').update(changes).eq('id', id).select().single();
      return (conversation: Conversation.fromMap(row), error: null);
    } catch (e) {
      _log('Updating chat', e);
      return (conversation: null, error: _say(e, what));
    }
  }
}

const _loggedOut = "You're logged out. Log in again and try.";

String _say(Object e, String what) => isNetworkError(e)
    ? "Couldn't $what. Check your internet and try again."
    : "Couldn't $what. Something went wrong, please try again.";

void _log(String what, Object e) {
  final details = e is PostgrestException
      ? 'PostgrestException message=${e.message} code=${e.code} details=${e.details} hint=${e.hint}'
      : '${e.runtimeType}: $e';
  debugPrint('$what failed: $details');
}

final chatService = ChatService();