import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/models/item.dart';
import 'package:pasa/models/profile.dart';
import 'package:pasa/services/items_service.dart';

// These only use items made here, so they never connect to Supabase.
Item make({
  String id = 'x',
  String title = 'Item',
  String description = '',
  String course = 'BSIT',
  String year = '1st year',
  ListingType type = ListingType.sell,
  double price = 0,
  double worth = 0,
  bool mine = false,
  ItemStatus status = ItemStatus.active,
}) =>
    Item(
      id: id,
      title: title,
      description: description,
      category: 'Textbooks',
      course: course,
      year: year,
      condition: 'Good',
      ownerName: 'Owner',
      ownerInfo: '',
      type: type,
      price: price,
      worth: worth,
      mine: mine,
      status: status,
    );

ItemsService serviceWith(List<Item> items) => ItemsService()..items = items;

void main() {
  test('browse filters by course, ignoring upper and lower case', () {
    final s = serviceWith([make(id: 'it', course: 'BSIT'), make(id: 'cs', course: 'BSCS')]);
    expect(s.browse(course: 'bsit').map((i) => i.id), ['it']);
  });

  test('items for all courses show under any course filter', () {
    final s = serviceWith([make(id: 'all', course: 'All courses'), make(id: 'it', course: 'BSIT')]);
    expect(s.browse(course: 'BSCS').map((i) => i.id), ['all']);
    expect(s.browse(course: 'Other').map((i) => i.id), ['all']);
  });

  test('browse filters by year level', () {
    final s = serviceWith([make(id: 'y1', year: '1st year'), make(id: 'y2', year: '2nd year')]);
    expect(s.browse(year: '2nd year').map((i) => i.id), ['y2']);
  });

  test('search also looks in the description', () {
    final s = serviceWith([
      make(id: 'set', title: 'Drafting set', description: 'Has a T-square'),
      make(id: 'book', title: 'Calculus book'),
    ]);
    expect(s.browse(query: 't-square').map((i) => i.id), ['set']);
  });

  test("browse includes the user's own items but not passed-on ones", () {
    final s = serviceWith([make(id: 'mine', mine: true), make(id: 'sold', status: ItemStatus.sold)]);
    expect(s.browse().map((i) => i.id), ['mine']);
  });

  test('impact counts passed-on items, using price when no value was given', () {
    final s = serviceWith([
      make(mine: true, status: ItemStatus.given, worth: 500),
      make(mine: true, status: ItemStatus.sold, price: 300),
      make(mine: true, worth: 1000), // still active
      make(status: ItemStatus.sold, worth: 900), // someone else's
    ]);
    expect(s.passedOnCount, 2);
    expect(s.passedOnItems.length, 2);
    expect(s.estimatedValueKept, 800);
  });

  test('price label shows pesos, Free or For swap', () {
    expect(make(price: 350).priceLabel, '₱350');
    expect(make(price: 99.5).priceLabel, '₱99.50');
    expect(make(type: ListingType.free).priceLabel, 'Free');
    expect(make(type: ListingType.swap).priceLabel, 'For swap');
  });

  test('an item row from Supabase becomes an Item', () {
    final item = Item.fromMap({
      'id': 'a1',
      'owner_id': 'u1',
      'title': 'Lab gown',
      'description': 'Size M',
      'category': 'Lab gowns',
      'course': 'BSCS',
      'year_level': '2nd year',
      'condition': 'Good',
      'listing_type': 'swap',
      'price': 0,
      'estimated_value': '400.00', // numeric columns can arrive as text
      'swap_for': 'Size L gown',
      'status': 'swapped',
      'photo_url': 'u1/a1/1.jpg',
      'created_at': '2026-12-01T10:00:00Z',
      'owner': {'full_name': 'Lloyd', 'course': 'BSCS', 'year_level': '4th year', 'campus': 'Main campus'},
    }, currentUserId: 'u1', saved: true);
    expect(item.mine, isTrue);
    expect(item.saved, isTrue);
    expect(item.type, ListingType.swap);
    expect(item.status, ItemStatus.swapped);
    expect(item.worth, 400);
    expect(item.ownerName, 'Lloyd');
    expect(item.ownerInfo, 'BSCS 4th year, Main campus');
    expect(item.createdAt, DateTime.utc(2026, 12, 1, 10));
  });

  test('an Item becomes a row to save, without price or swap_for when they do not apply', () {
    final free = make(type: ListingType.free, price: 50).toMap();
    expect(free['listing_type'], 'free');
    expect(free['price'], 0);
    expect(free['swap_for'], isNull);
    expect(free['year_level'], '1st year');
  });

  test('a profile row becomes a Profile', () {
    final p = Profile.fromMap({'id': 'u1', 'email': 'a@pasa.edu.ph', 'full_name': 'Rjay', 'course': 'BSIT'});
    expect(p.fullName, 'Rjay');
    expect(p.yearLevel, '');
    expect(p.toMap().containsKey('email'), isFalse);
  });
}
