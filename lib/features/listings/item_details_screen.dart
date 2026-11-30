import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/item_card.dart';
import '../../shared/widgets/type_tag.dart';
import '../../services/chat_service.dart';
import '../../services/items_service.dart';
import '../messages/chat_screen.dart';

void openItemDetails(BuildContext context, Item item) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item)));

/// Used by every heart button, so a failed save always tells the user.
Future<void> toggleSave(BuildContext context, Item item) async {
  final messenger = ScaffoldMessenger.of(context);
  final error = await itemsService.toggleSave(item);
  if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
}

class ItemDetailsScreen extends StatelessWidget {
  final Item item;
  const ItemDetailsScreen({super.key, required this.item});

  ItemStatus get _completedStatus => switch (item.type) {
        ListingType.free => ItemStatus.given,
        ListingType.swap => ItemStatus.swapped,
        ListingType.sell => ItemStatus.sold,
      };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final container = Theme.of(context).colorScheme.primaryContainer;
    return ListenableBuilder(
      listenable: itemsService,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          actions: [
            if (!item.mine)
              IconButton(
                tooltip: item.saved ? 'Remove from saved' : 'Save item',
                icon: Icon(item.saved ? Icons.favorite : Icons.favorite_border, color: item.saved ? AppColors.danger : AppColors.ink),
                onPressed: () => toggleSave(context, item),
              ),
          ],
        ),
        body: ContentWidth(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              ExcludeSemantics(child: ItemPhoto(item, height: 220, radius: 24, iconSize: 96)),
              const SizedBox(height: 16),
              Semantics(header: true, child: Text(item.title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
              const SizedBox(height: 4),
              Text(item.priceLabel, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TypeTag(item),
                  Chip(label: Text(item.condition), backgroundColor: container),
                  Chip(label: Text(item.category), backgroundColor: container),
                  Chip(label: Text('${item.course} ${item.year}'), backgroundColor: container),
                ],
              ),
              const SizedBox(height: 16),
              Text(item.description, style: text.bodyLarge?.copyWith(height: 1.4)),
              if (item.swapFor != null) ...[
                const SizedBox(height: 12),
                Text('Looking for in return', style: text.titleSmall),
                Text(item.swapFor!, style: text.bodyLarge),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: CircleAvatar(
                        backgroundColor: AppColors.marigold,
                        // Owners with no name yet would crash on [0], so show "?" instead.
                        child: Text(item.ownerName.trim().isEmpty ? '?' : item.ownerName.trim()[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.ownerName.trim().isEmpty ? 'Unknown owner' : item.ownerName, style: text.titleMedium?.copyWith(color: AppColors.ink)),
                          Text(item.ownerInfo, style: text.bodySmall?.copyWith(color: AppColors.inkMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: _Actions(item: item, completedStatus: _completedStatus),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatefulWidget {
  final Item item;
  final ItemStatus completedStatus;
  const _Actions({required this.item, required this.completedStatus});

  @override
  State<_Actions> createState() => _ActionsState();
}

class _ActionsState extends State<_Actions> {
  bool _busy = false;

  Item get item => widget.item;
  ItemStatus get completedStatus => widget.completedStatus;

  Future<void> _mark() async {
    setState(() => _busy = true);
    final error = await itemsService.markItem(item, completedStatus);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text("It will be removed for everyone, with its photo. This can't be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    final error = await itemsService.deleteItem(item);
    if (!mounted) return;
    setState(() => _busy = false);
    final messenger = ScaffoldMessenger.of(context);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Item deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) return const Center(heightFactor: 1.5, child: CircularProgressIndicator());
    if (item.mine) {
      if (item.status != ItemStatus.active) {
        return Text('Marked as ${item.status.name}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium);
      }
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(onPressed: _delete, child: const Text('Delete')),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _mark,
              child: Text('Mark as ${completedStatus.name}'),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reporting is not implemented yet in this prototype.')),
            ),
            child: const Text('Report'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FilledButton.icon(
            onPressed: () {
              chatService.openChat(item);
              Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(item: item)));
            },
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Message owner'),
          ),
        ),
      ],
    );
  }
}