import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const PageHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: text.headlineMedium)),
          if (subtitle != null) Text(subtitle!, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
        ],
      ),
    );
  }
}