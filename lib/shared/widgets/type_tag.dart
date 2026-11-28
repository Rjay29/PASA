import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/item.dart';

class TypeTag extends StatelessWidget {
  final Item item;
  const TypeTag(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    final free = item.type == ListingType.free;
    final background = free ? AppColors.marigold : (item.type == ListingType.swap ? AppColors.ink : AppColors.teal);
    final foreground = free ? AppColors.ink : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(item.tag, style: TextStyle(color: foreground, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}