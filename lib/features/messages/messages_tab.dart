import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../services/chat_service.dart';
import '../../services/items_service.dart' show LoadState;
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/page_header.dart';
import 'chat_screen.dart';

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});

  Future<void> _refresh(BuildContext context) async {
    final ok = await chatService.load();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(chatService.loadError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final threads = chatService.threads;
    final me = chatService.currentUserId;

    if (threads.isEmpty && chatService.state == LoadState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (threads.isEmpty && chatService.state == LoadState.failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyState(Icons.cloud_off, chatService.loadError),
            FilledButton(onPressed: chatService.load, child: const Text('Retry')),
          ],
        ),
      );
    }

    return ContentWidth(
      child: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: PageHeader(title: 'Messages', subtitle: 'Arrange meetups with owners')),
            if (threads.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(Icons.chat_bubble_outline, 'No chats yet. Open an item and tap Message owner.'),
              )
            else
              SliverList.builder(
                itemCount: threads.length,
                itemBuilder: (ctx, i) {
                  final t = threads[i];
                  final last = t.last;
                  final preview = last == null ? 'No messages yet' : '${last.senderId == me ? 'You: ' : ''}${last.body}';
                  final sent = last?.createdAt;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: categoryTint(t.item.category),
                      child: Icon(categoryIcon(t.item.category), color: AppColors.teal),
                    ),
                    title: Text(t.otherName, style: Theme.of(ctx).textTheme.titleMedium),
                    subtitle: Text('${t.item.title}\n$preview', maxLines: 2, overflow: TextOverflow.ellipsis),
                    isThreeLine: true,
                    trailing: sent == null
                        ? null
                        : Text(
                            TimeOfDay.fromDateTime(sent.toLocal()).format(ctx),
                            style: const TextStyle(fontSize: 11, color: AppColors.inkMuted),
                          ),
                    onTap: () => Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(item: t.item, conversation: t.conversation, otherName: t.otherName),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}