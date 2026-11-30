import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';
import '../../shared/widgets/choice_chip_row.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/item_card.dart';
import '../../shared/widgets/page_header.dart';
import '../../services/auth_service.dart';
import '../../services/items_service.dart';
import '../listings/item_details_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _query = '';
  int _category = 0;
  int _type = 0;
  String? _course;
  int _year = 0;

  static const _typeFilters = <ListingType?>[null, ListingType.free, ListingType.swap, ListingType.sell];
  static const _chipPadding = EdgeInsets.symmetric(horizontal: 16);

  /// Items from the user's own course and year level are listed first.
  int _relevance(Item i) => (i.course == authService.course ? 2 : 0) + (i.year == authService.year ? 1 : 0);

  int _byRelevanceThenNewest(Item a, Item b) {
    final byRelevance = _relevance(b) - _relevance(a);
    if (byRelevance != 0) return byRelevance;
    final aTime = a.createdAt, bTime = b.createdAt;
    return (aTime == null || bTime == null) ? 0 : bTime.compareTo(aTime);
  }

  Future<void> _refresh() async {
    final ok = await itemsService.load();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Couldn't refresh. Check your internet and try again.")));
    }
  }

  String _greeting() {
    final first = authService.name.trim().split(RegExp(r'\s+')).first;
    return first.isEmpty ? 'Hi there' : 'Hi, $first';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final items = itemsService.browse(
      query: _query,
      category: _category == 0 ? null : categories[_category - 1],
      type: _typeFilters[_type],
      course: _course,
      year: _year == 0 ? null : years[_year - 1],
    )..sort(_byRelevanceThenNewest);

    return ContentWidth(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          // Lets pull to refresh work even when the list is too short to scroll.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(title: _greeting(), subtitle: 'What does your semester need?'),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        labelText: 'Search items',
                        hintText: 'Textbooks, uniforms, calculators',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  _FilterLabel('Category'),
                  ChoiceChipRow(
                    labels: ['All', ...categories],
                    selected: _category,
                    onSelected: (i) => setState(() => _category = i),
                    padding: _chipPadding,
                  ),
                  _FilterLabel('Type'),
                  ChoiceChipRow(
                    labels: const ['Any', 'Free', 'For swap', 'For sale'],
                    selected: _type,
                    onSelected: (i) => setState(() => _type = i),
                    padding: _chipPadding,
                  ),
                  _FilterLabel('Year level'),
                  ChoiceChipRow(
                    labels: ['Any year', ...years],
                    selected: _year,
                    onSelected: (i) => setState(() => _year = i),
                    padding: _chipPadding,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: DropdownButtonFormField<String?>(
                      initialValue: _course,
                      decoration: const InputDecoration(labelText: 'Course'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Any course')),
                        for (final c in courses) DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) => setState(() => _course = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text('Matched to ${authService.course} ${authService.year} first', style: text.titleMedium),
                          ),
                        ),
                        Text('${items.length} items', style: text.bodySmall?.copyWith(color: AppColors.inkMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _emptyOrStatus())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                sliver: SliverGrid.builder(
                  gridDelegate: itemGridDelegate(context),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) => ItemCard(
                    item: items[i],
                    onTap: () => openItemDetails(ctx, items[i]),
                    onToggleSave: () => itemsService.toggleSave(items[i]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// What to show when the grid is empty: still loading, failed, nothing posted, or filtered out.
  Widget _emptyOrStatus() {
    final nothingPosted = itemsService.browse().isEmpty;
    if (nothingPosted && itemsService.state == LoadState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (nothingPosted && itemsService.state == LoadState.failed) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const EmptyState(Icons.cloud_off, "Couldn't load items. Check your internet and try again."),
          FilledButton(onPressed: itemsService.load, child: const Text('Retry')),
        ],
      );
    }
    if (nothingPosted) return const EmptyState(Icons.inventory_2_outlined, 'No items yet. Be the first to post one.');
    return const EmptyState(Icons.search_off, 'Nothing matches. Try another filter or post your own item.');
  }
}

class _FilterLabel extends StatelessWidget {
  final String label;
  const _FilterLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.inkMuted)),
  );
}
