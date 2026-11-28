enum ListingType { sell, swap, free }

enum ItemStatus { active, given, swapped, sold }

class Item {
  final String id, title, description, category, course, year, condition;
  final String ownerName, ownerInfo;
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
    required this.type,
    this.price = 0,
    this.worth = 0,
    this.swapFor,
    this.mine = false,
    this.status = ItemStatus.active,
    this.saved = false,
  });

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