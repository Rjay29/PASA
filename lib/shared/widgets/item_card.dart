import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../models/item.dart';
import 'type_tag.dart';

SliverGridDelegate itemGridDelegate(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(1.0);
  return _ItemGridDelegate(
    maxCrossAxisExtent: 220,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    mainAxisExtent: 176 + 56 * scale,
  );
}

class _ItemGridDelegate extends SliverGridDelegateWithMaxCrossAxisExtent {
  const _ItemGridDelegate({
    required super.maxCrossAxisExtent,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
    super.mainAxisExtent,
  });

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    // On app start the phone can report a zero-width screen for one frame.
    // Draw nothing then, instead of tripping the grid's debug check.
    if (constraints.crossAxisExtent <= 0) {
      return const SliverGridRegularTileLayout(
        crossAxisCount: 1,
        mainAxisStride: 0,
        crossAxisStride: 0,
        childMainAxisExtent: 0,
        childCrossAxisExtent: 0,
        reverseCrossAxis: false,
      );
    }
    return super.getLayout(constraints);
  }
}

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  const ItemCard({super.key, required this.item, required this.onTap, required this.onToggleSave});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        Semantics(
          button: true,
          label: item.semanticLabel,
          excludeSemantics: true,
          onTap: onTap,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 136,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: categoryTint(item.category), borderRadius: BorderRadius.circular(14)),
                    child: Center(child: Icon(categoryIcon(item.category), size: 48, color: AppColors.teal)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium?.copyWith(color: AppColors.ink)),
                        Text(
                          '${item.condition} \u00B7 ${item.course} ${item.year}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(left: 16, top: 16, child: IgnorePointer(child: ExcludeSemantics(child: TypeTag(item)))),
        Positioned(
          right: 8,
          top: 8,
          child: IconButton(
            tooltip: item.saved ? 'Remove ${item.title} from saved' : 'Save ${item.title}',
            style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.85)),
            onPressed: onToggleSave,
            icon: Icon(
              item.saved ? Icons.favorite : Icons.favorite_border,
              color: item.saved ? AppColors.danger : AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}