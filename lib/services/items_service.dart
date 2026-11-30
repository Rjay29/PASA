import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/seed_items.dart';
import '../models/item.dart';
import 'auth_service.dart';

enum LoadState { loading, ready, failed }

/// Listings, saved items and profile counts. Uses Supabase when env.json is
/// given, otherwise the fake items so the app still runs offline and in tests.
class ItemsService extends ChangeNotifier {
  // Fetch the owner with each item so cards can show who posted it.
  static const _select = '*, owner:profiles(full_name, course, year_level, campus)';

  List<Item> items = buildSeedItems();
  LoadState state = LoadState.ready;
  bool _useSupabase = false;
  String? _loadedFor;

  SupabaseClient get _db => Supabase.instance.client;
  String? get _userId => _db.auth.currentUser?.id;

  /// Call once after authService.useSupabase().
  void useSupabase() {
    _useSupabase = true;
    items = [];
    state = LoadState.loading;
    // Reload when someone logs in, and clear the list when they log out.
    authService.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    final uid = authService.loggedIn ? _userId : null;
    if (uid == _loadedFor) return;
    if (uid == null) {
      _loadedFor = null;
      items = [];
      state = LoadState.loading;
      notifyListeners();
      return;
    }
    load();
  }

  /// Returns false when loading failed, so pull to refresh can say so.
  Future<bool> load() async {
    final uid = _userId;
    if (!_useSupabase || uid == null) return true;
    _loadedFor = uid;
    state = LoadState.loading;
    notifyListeners();
    try {
      final rows = await _db
          .from('items')
          .select(_select)
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(500);
      // Skip if the user logged out or switched accounts while this was loading.
      if (_userId != uid) return true;
      items = [for (final r in rows) Item.fromMap(r, currentUserId: uid)];
      state = LoadState.ready;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Could not load items: $e');
      state = LoadState.failed;
      notifyListeners();
      return false;
    }
  }

  List<Item> browse({String query = '', String? category, ListingType? type, String? course, String? year}) {
    final q = query.trim().toLowerCase();
    // Posted items store the course as typed, so "BSED" should match "BSEd".
    final c = course?.toLowerCase();
    return items
        .where((i) =>
            !i.mine &&
            i.status == ItemStatus.active &&
            (category == null || i.category == category) &&
            (type == null || i.type == type) &&
            (c == null || i.course.toLowerCase() == c) &&
            (year == null || i.year == year) &&
            (q.isEmpty || i.title.toLowerCase().contains(q) || i.description.toLowerCase().contains(q)))
        .toList();
  }

  /// Items keep only the photo's storage path, so moving to a new Supabase
  /// project doesn't break old photos. This turns it into a link to load.
  String? photoLink(Item i) {
    final path = i.photoUrl;
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    if (!_useSupabase) return null;
    return _db.storage.from('item-photos').getPublicUrl(path);
  }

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
