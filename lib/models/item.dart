enum ListingType { sell, swap, free }

enum ItemStatus { active, given, swapped, sold }

class Item {
  final String id, title, description, category, course, year, condition;
  final String ownerName, ownerInfo;
  /// profiles.id of the owner. Null for the in-memory fake data.
  final String? ownerId;
  final String? photoUrl;
  final ListingType type;
  final double price;
  final double worth;
  /// What the owner wants in return. Only set for swaps.
  final String? swapFor;
  final bool mine;
  ItemStatus status;
  bool saved;

  Item({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.course,
    required this.year,
    required this.condition,
    required this.ownerName,
    required this.ownerInfo,
    this.ownerId,
    this.photoUrl,
    required this.type,
    this.price = 0,
    this.worth = 0,
    this.swapFor,
    this.mine = false,
    this.status = ItemStatus.active,
    this.saved = false,
  });

  /// Builds an item from a row of public.items.
  ///
  /// Select the owner with it to fill ownerName/ownerInfo:
  /// `select('*, owner:profiles(full_name, course, year_level, campus)')`.
  /// [currentUserId] sets [mine]; [saved] comes from public.saved_items.
  factory Item.fromMap(Map<String, dynamic> m, {String? currentUserId, bool saved = false}) {
    final owner = m['owner'] as Map<String, dynamic>?;
    final ownerId = m['owner_id'] as String?;
    return Item(
      id: m['id'] as String,
      title: m['title'] as String,
      description: (m['description'] as String?) ?? '',
      category: m['category'] as String,
      course: m['course'] as String,
      year: m['year_level'] as String,
      condition: m['condition'] as String,
      ownerId: ownerId,
      ownerName: (owner?['full_name'] as String?) ?? '',
      ownerInfo: owner == null ? '' : '${owner['course']} ${owner['year_level']}, ${owner['campus']}',
      photoUrl: m['photo_url'] as String?,
      type: ListingType.values.byName(m['listing_type'] as String),
      price: _toDouble(m['price']),
      worth: _toDouble(m['estimated_value']),
      swapFor: m['swap_for'] as String?,
      mine: currentUserId != null && ownerId == currentUserId,
      status: ItemStatus.values.byName((m['status'] as String?) ?? 'active'),
      saved: saved,
    );
  }

  /// Columns for inserting/updating public.items. id and timestamps are set by the database.
  Map<String, dynamic> toMap() => {
        'owner_id': ownerId,
        'title': title,
        'description': description,
        'category': category,
        'course': course,
        'year_level': year,
        'condition': condition,
        'listing_type': type.name,
        'price': type == ListingType.sell ? price : 0,
        'estimated_value': worth,
        'swap_for': type == ListingType.swap ? swapFor : null,
        'status': status.name,
        'photo_url': photoUrl,
      };

  static double _toDouble(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

  String get tag => switch (type) {
        ListingType.free => 'FREE',
        ListingType.swap => 'SWAP',
        ListingType.sell => '\u20B1${price.toStringAsFixed(0)}',
      };

  String get semanticLabel {
    final offer = switch (type) {
      ListingType.free => 'free',
      ListingType.swap => 'for swap',
      ListingType.sell => 'for sale, ${price.toStringAsFixed(0)} pesos',
    };
    return '$title, $offer, $condition condition, $course $year';
  }
}