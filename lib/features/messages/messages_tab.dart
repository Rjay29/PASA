import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/page_header.dart';
import '../../services/chat_service.dart';
import 'chat_screen.dart';

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = chatService.chats.values.toList();
    return ContentWidth(
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: PageHeader(title: 'Messages', subtitle: 'Arrange meetups with owners')),
          if (chats.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(Icons.chat_bubble_outline, 'No chats yet. Open an item and tap Message owner.'),
            )
          else
            SliverList.builder(
              itemCount: chats.length,
              itemBuilder: (ctx, i) {
                final chat = chats[i];
                final last = chat.msgs.isEmpty ? 'No messages yet' : chat.msgs.last.text;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: categoryTint(chat.item.category),
                    child: Icon(categoryIcon(chat.item.category), color: AppColors.teal),
                  ),
                  title: Text(chat.item.ownerName, style: Theme.of(ctx).textTheme.titleMedium),
                  subtitle: Text('${chat.item.title}\n$last', maxLines: 2, overflow: TextOverflow.ellipsis),
                  isThreeLine: true,
                  onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ChatScreen(item: chat.item))),
                );
              },
            ),
        ],
      ),
    );
  }
}