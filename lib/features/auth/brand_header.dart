import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class BrandHeader extends StatelessWidget {
  final String tagline;
  const BrandHeader(this.tagline, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.swap_horiz_rounded, color: AppColors.marigold),
              ),
            ),
            const SizedBox(width: 12),
            const Text('pasa', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppColors.teal, letterSpacing: -1)),
          ],
        ),
        const SizedBox(height: 8),
        Text(tagline, style: const TextStyle(fontSize: 16, color: AppColors.inkMuted)),
      ],
    );
  }
}