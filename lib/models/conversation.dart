/// A row of public.conversations: one chat per (item, buyer). The seller owns the item.
class Conversation {
  final String id, itemId, buyerId, sellerId;
  final String? meetup;
  final bool meetupAgreed;
  final DateTime? createdAt, updatedAt;

  const Conversation({
    required this.id,
    required this.itemId,
    required this.buyerId,
    required this.sellerId,
    this.meetup,
    this.meetupAgreed = false,
    this.createdAt,
    this.updatedAt,
  });

  factory Conversation.fromMap(Map<String, dynamic> m) => Conversation(
        id: m['id'] as String,
        itemId: m['item_id'] as String,
        buyerId: m['buyer_id'] as String,
        sellerId: m['seller_id'] as String,
        meetup: m['meetup'] as String?,
        meetupAgreed: (m['meetup_agreed'] as bool?) ?? false,
        createdAt: DateTime.tryParse('${m['created_at'] ?? ''}'),
        updatedAt: DateTime.tryParse('${m['updated_at'] ?? ''}'),
      );

  /// Columns for inserting/updating. id and timestamps are set by the database.
  Map<String, dynamic> toMap() => {
        'item_id': itemId,
        'buyer_id': buyerId,
        'seller_id': sellerId,
        'meetup': meetup,
        'meetup_agreed': meetupAgreed,
      };
}
