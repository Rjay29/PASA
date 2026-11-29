import 'package:flutter/foundation.dart';
import '../data/seed_items.dart';
import '../models/item.dart';

/// Listings, saved items and the profile counters. Uses the in-memory fake data for now;
/// feat/items moves it to Supabase.
class ItemsService extends ChangeNotifier {
  final List<Item> items = buildSeedItems();

  List<Item> browse({String query = '', String? category, ListingType? type}) => items
      .where((i) =>
          !i.mine &&
          i.status == ItemStatus.active &&
          (category == null || i.category == category) &&
          (type == null || i.type == type) &&
          (query.isEmpty || i.title.toLowerCase().contains(query.toLowerCase())))
      .toList();

  List<Item> get savedItems => items.where((i) => i.saved && i.status == ItemStatus.active).toList();
  List<Item> myItems(ItemStatus s) => items.where((i) => i.mine && i.status == s).toList();
  int get passedOnCount => items.where((i) => i.mine && i.status != ItemStatus.active).length;
  double get estimatedValueKept =>
      items.where((i) => i.mine && i.status != ItemStatus.active).fold(0.0, (sum, i) => sum + i.worth);

  void addItem(Item i) {
    items.insert(0, i);
    notifyListeners();
  }

  void toggleSave(Item i) {
    i.saved = !i.saved;
    notifyListeners();
  }

  void markItem(Item i, ItemStatus s) {
    i.status = s;
    notifyListeners();
  }

  void removeItem(Item i) {
    items.remove(i);
    notifyListeners();
  }
}

final itemsService = ItemsService();
