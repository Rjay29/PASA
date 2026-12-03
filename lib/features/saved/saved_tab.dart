import 'package:flutter/material.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/item_card.dart';
import '../../shared/widgets/page_header.dart';
import '../../services/items_service.dart';
import '../listings/item_details_screen.dart';

class SavedTab extends StatelessWidget {
  const SavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = itemsService.savedItems;
    return ContentWidth(
      child: RefreshIndicator(
        onRefresh: itemsService.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(
              child: PageHeader(title: 'Saved', subtitle: 'Items you want to come back to'),
            ),
            if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(Icons.favorite_border, 'Tap the heart on an item to keep it here.'),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                sliver: SliverGrid.builder(
                  gridDelegate: itemGridDelegate(context),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) =>
                      ItemCard(item: items[i], onTap: () => openItemDetails(ctx, items[i]), onToggleSave: () => toggleSave(ctx, items[i])),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
