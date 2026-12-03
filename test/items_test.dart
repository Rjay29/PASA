import 'package:flutter_test/flutter_test.dart';
import 'package:pasa/models/item.dart';
import 'package:pasa/services/items_service.dart';

// Tests run without env.json, so ItemsService uses the fake items.
void main() {
  test('browse filters by course, ignoring upper and lower case', () {
    final found = ItemsService().browse(course: 'bsit');
    expect(found, isNotEmpty);
    expect(found.every((i) => i.course == 'BSIT' || i.course == 'All courses'), isTrue);
  });

  test('items for all courses show under any course filter', () async {
    final service = ItemsService();
    await service.postItem(Item(
      id: 'all',
      title: 'Ballpen set',
      description: '',
      category: 'Others',
      course: 'All courses',
      year: '1st year',
      condition: 'New',
      ownerName: 'Me',
      ownerInfo: '',
      type: ListingType.free,
    ));
    expect(service.browse(course: 'BSCS').map((i) => i.id), contains('all'));
    expect(service.browse(course: 'Other').map((i) => i.id), contains('all'));
  });

  test('browse filters by year level', () {
    final found = ItemsService().browse(year: '1st year');
    expect(found, isNotEmpty);
    expect(found.every((i) => i.year == '1st year'), isTrue);
  });

  test('search also looks in the description', () {
    final found = ItemsService().browse(query: 't-square');
    expect(found.map((i) => i.title), ['Engineering drafting set']);
  });

  test("browse includes the user's own active items", () {
    expect(ItemsService().browse().any((i) => i.mine), isTrue);
  });

  test('price label shows pesos or Free', () {
    Item make(ListingType type, double price) => Item(
          id: 'x',
          title: 't',
          description: '',
          category: 'Textbooks',
          course: 'BSIT',
          year: '1st year',
          condition: 'Good',
          ownerName: '',
          ownerInfo: '',
          type: type,
          price: price,
        );
    expect(make(ListingType.sell, 350).priceLabel, '₱350');
    expect(make(ListingType.sell, 99.5).priceLabel, '₱99.50');
    expect(make(ListingType.free, 0).priceLabel, 'Free');
  });

  test('posting in fake mode adds the item to my active listings', () async {
    final service = ItemsService();
    final before = service.myItems(ItemStatus.active).length;
    final error = await service.postItem(Item(
      id: 'new',
      title: 'Lab manual',
      description: '',
      category: 'Textbooks',
      course: 'BSIT',
      year: '2nd year',
      condition: 'Good',
      ownerName: 'Me',
      ownerInfo: '',
      type: ListingType.free,
      mine: true,
    ));
    expect(error, isNull);
    expect(service.myItems(ItemStatus.active).length, before + 1);
  });
}
