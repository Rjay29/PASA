import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/seed_items.dart';
import '../models/chat.dart';
import '../models/item.dart';

class AppState extends ChangeNotifier {
  bool loggedIn = false;
  String name = 'Mark Reyes', course = 'BSIT', year = '3rd year', campus = 'Main campus';

  final List<Item> items = buildSeedItems();
  final Map<String, Chat> chats = {};

  // --- Auth (prototype: no credential check, no server) ---
  void login() {
    loggedIn = true;
    notifyListeners();
  }

  void signUp(String name, String course, String year, String campus) {
    this.name = name;
    this.course = course;
    this.year = year;
    this.campus = campus;
    loggedIn = true;
    notifyListeners();
  }

  void logout() {
    loggedIn = false;
    notifyListeners();
  }

  // --- Listings ---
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

  // --- Chat ---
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

final appState = AppState();