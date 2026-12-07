import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../services/items_service.dart';
import '../listings/post_item_screen.dart';
import '../messages/messages_tab.dart';
import '../profile/profile_tab.dart';
import '../saved/saved_tab.dart';
import '../price_insights/price_insights_screen.dart';
import 'home_tab.dart';

class _Destination {
  final String label;
  final IconData icon, selectedIcon;
  const _Destination(this.label, this.icon, this.selectedIcon);
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _destinations = [
    _Destination('Home', Icons.home_outlined, Icons.home),
    _Destination('Saved', Icons.favorite_border, Icons.favorite),
    _Destination('Insights', Icons.bar_chart_outlined, Icons.bar_chart),
    _Destination('Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
    _Destination('Profile', Icons.person_outline, Icons.person),
  ];

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final content = SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([authService, itemsService, chatService]),
        builder: (_, __) => IndexedStack(
          index: _index,
          // Not const, so the tabs redraw when the data changes.
          children: [
            HomeTab(),
            SavedTab(),
            const PriceInsightsTab(),
            MessagesTab(),
            ProfileTab(),
          ],
        ),
      ),
    );

    return Scaffold(
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            )
          : content,
      floatingActionButton: _index == 2
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.marigold,
              foregroundColor: AppColors.ink,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PostItemScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text(
                'Post item',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
    );
  }
}
