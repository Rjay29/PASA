import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/models/conversation.dart';
import 'package:pasa/models/item.dart';
import 'package:pasa/models/message.dart';
import 'package:pasa/services/chat_service.dart';

Item makeItem(String id) => Item(
      id: id,
      title: 'Item $id',
      description: '',
      category: 'Textbooks',
      course: 'BSIT',
      year: '1st year',
      condition: 'Good',
      ownerName: 'Owner',
      ownerInfo: '',
      type: ListingType.sell,
    );

Conversation makeChat(String id, String itemId, {String buyer = 'me', String seller = 'other'}) =>
    Conversation(id: id, itemId: itemId, buyerId: buyer, sellerId: seller);

Message makeMessage(String id, String chatId, DateTime at, {String sender = 'me'}) =>
    Message(id: id, conversationId: chatId, senderId: sender, body: 'hello $id', createdAt: at);

void main() {
  test('a conversation reads its meetup fields and knows the other person', () {
    final c = Conversation.fromMap({
      'id': 'c1',
      'item_id': 'i1',
      'buyer_id': 'buyer',
      'seller_id': 'seller',
      'meetup': 'Library entrance, 12/8/2026 at 3:00 PM',
      'meetup_by': 'buyer',
      'meetup_agreed': true,
      'created_at': '2026-12-01T08:00:00Z',
    });
    expect(c.meetup, startsWith('Library'));
    expect(c.meetupBy, 'buyer');
    expect(c.meetupAgreed, isTrue);
    expect(c.otherUserId('buyer'), 'seller');
    expect(c.otherUserId('seller'), 'buyer');
    expect(c.toMap()['meetup_by'], 'buyer');
  });

  test('a conversation without a meetup has sensible defaults', () {
    final c = Conversation.fromMap({'id': 'c', 'item_id': 'i', 'buyer_id': 'b', 'seller_id': 's'});
    expect(c.meetup, isNull);
    expect(c.meetupBy, isNull);
    expect(c.meetupAgreed, isFalse);
  });

  test('a message reads from and writes to the database format', () {
    final m = Message.fromMap({
      'id': 'm1',
      'conversation_id': 'c1',
      'sender_id': 'u1',
      'body': 'Is this still available?',
      'created_at': '2026-12-01T08:00:00Z',
    });
    expect(m.body, 'Is this still available?');
    expect(m.createdAt, isNotNull);
    expect(m.toMap(), {'conversation_id': 'c1', 'sender_id': 'u1', 'body': 'Is this still available?'});
  });

  test('chats are listed newest activity first, with the other person\'s name', () {
    final threads = ChatService.buildThreads(
      uid: 'me',
      conversations: [makeChat('old', 'a'), makeChat('new', 'b')],
      items: [makeItem('a'), makeItem('b')],
      names: {'other': 'Ana Cruz'},
      messages: [
        makeMessage('1', 'old', DateTime(2026, 12, 1, 9)),
        makeMessage('2', 'new', DateTime(2026, 12, 2, 9)),
        makeMessage('3', 'old', DateTime(2026, 12, 1, 10)),
      ],
    );
    expect(threads.map((t) => t.conversation.id), ['new', 'old']);
    expect(threads.first.otherName, 'Ana Cruz');
    // The latest message of "old" is the one sent at 10:00.
    expect(threads.last.last?.id, '3');
  });

  test('a seller does not see empty chats, but a buyer sees the one they opened', () {
    final asSeller = ChatService.buildThreads(
      uid: 'seller',
      conversations: [makeChat('c', 'a', buyer: 'buyer', seller: 'seller')],
      items: [makeItem('a')],
      names: {'buyer': 'Mark'},
      messages: [],
    );
    expect(asSeller, isEmpty);

    final asBuyer = ChatService.buildThreads(
      uid: 'buyer',
      conversations: [makeChat('c', 'a', buyer: 'buyer', seller: 'seller')],
      items: [makeItem('a')],
      names: {'seller': 'Ana'},
      messages: [],
    );
    expect(asBuyer.length, 1);
    expect(asBuyer.first.last, isNull);
  });

  test('a chat whose item is gone is left out, and a missing name becomes Student', () {
    final threads = ChatService.buildThreads(
      uid: 'me',
      conversations: [makeChat('gone', 'missing'), makeChat('here', 'a')],
      items: [makeItem('a')],
      names: {},
      messages: [],
    );
    expect(threads.map((t) => t.conversation.id), ['here']);
    expect(threads.first.otherName, 'Student');
  });
}