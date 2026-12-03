import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../models/item.dart';
import '../../shared/widgets/choice_chip_row.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/type_tag.dart';
import '../../services/auth_service.dart';
import '../../services/items_service.dart';
import '../listings/item_details_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _tab = 0;

  Future<void> _moveBack(Item item) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await itemsService.markItem(item, ItemStatus.active);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Moved back to active.')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // White cards suit the cream light theme but glare in dark mode, so use the theme's colours there.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final passedOn = _tab == 1;
    final listings = passedOn ? itemsService.passedOnItems : itemsService.myItems(ItemStatus.active);
    final words = authService.name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.isEmpty ? '?' : words.map((w) => w[0]).take(2).join().toUpperCase();

    return ContentWidth(
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 104),
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.marigold,
                  child: Text(initials, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(authService.name, style: text.titleLarge)),
                    Text('${authService.course} ${authService.year}, ${authService.campus}', style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Not const: a const card never redraws, so the counts stayed stuck.
          _ImpactCard(),
          const SizedBox(height: 20),
          Semantics(header: true, child: Text('My listings', style: text.titleMedium)),
          const SizedBox(height: 8),
          ChoiceChipRow(
            labels: const ['Active', 'Passed on'],
            selected: _tab,
            onSelected: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 8),
          if (listings.isEmpty) const SizedBox(height: 180, child: EmptyState(Icons.inventory_2_outlined, 'Nothing here yet.')),
          for (final item in listings)
            Card(
              color: dark ? scheme.surfaceContainerHighest : Colors.white,
              elevation: 0,
              child: ListTile(
                leading: CircleAvatar(backgroundColor: categoryTint(item.category), child: Icon(categoryIcon(item.category), color: AppColors.teal)),
                title: Text(item.title, style: text.titleMedium?.copyWith(color: dark ? scheme.onSurface : AppColors.ink)),
                // Passed-on items say how, like "Sold".
                subtitle: Text(
                  passedOn ? '${item.status.label} · ${item.condition}' : item.condition,
                  style: text.bodySmall?.copyWith(color: dark ? scheme.onSurfaceVariant : AppColors.inkMuted),
                ),
                trailing: passedOn
                    ? PopupMenuButton<void>(
                        tooltip: 'More options for ${item.title}',
                        itemBuilder: (_) => [PopupMenuItem(onTap: () => _moveBack(item), child: const Text('Move back to active'))],
                      )
                    : TypeTag(item),
                onTap: () => openItemDetails(context, item),
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(onPressed: authService.logOut, icon: const Icon(Icons.logout), label: const Text('Log out')),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard();

  @override
  Widget build(BuildContext context) {
    const number = TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.marigold);
    const label = TextStyle(color: Colors.white);
    return Semantics(
      container: true,
      label: '${itemsService.passedOnCount} items passed on. Estimated value kept in use: '
          '${itemsService.estimatedValueKept.toStringAsFixed(0)} pesos. Based on values you entered.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('${itemsService.passedOnCount}', style: number), const Text('items passed on', style: label)],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('\u20B1${itemsService.estimatedValueKept.toStringAsFixed(0)}', style: number),
                      const Text('estimated value kept in use', style: label),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Based on values you entered. Not verified.', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}