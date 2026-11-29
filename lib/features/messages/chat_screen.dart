import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../models/chat.dart';
import '../../models/item.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/type_tag.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final Item item;
  const ChatScreen({super.key, required this.item});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(Chat chat, String text) {
    if (text.trim().isEmpty) return;
    chatService.sendMessage(chat, text.trim());
    _controller.clear();
  }

  Future<void> _proposeMeetup(Chat chat) async {
    final spot = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Pick a campus spot', style: Theme.of(sheet).textTheme.titleMedium),
            ),
            for (final s in meetSpots)
              ListTile(leading: const Icon(Icons.place_outlined), title: Text(s), onTap: () => Navigator.pop(sheet, s)),
          ],
        ),
      ),
    );
    if (spot == null || !mounted) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 15, minute: 0));
    if (time == null || !mounted) return;
    chatService.proposeMeetup(chat, '$spot, ${date.month}/${date.day}/${date.year} at ${time.format(context)}');
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final chat = chatService.chatFor(item);
    return Scaffold(
      appBar: AppBar(title: Text(item.ownerName)),
      body: ContentWidth(
        maxWidth: 720,
        child: ListenableBuilder(
          listenable: chatService,
          builder: (context, _) {
            final rows = <Widget>[
              _ItemStrip(item: item),
              if (chat.msgs.isEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: ActionChip(label: const Text('Is this still available?'), onPressed: () => _send(chat, 'Is this still available?')),
                ),
              for (final m in chat.msgs) _Bubble(msg: m),
              if (chat.meetup != null)
                _MeetupCard(chat: chat, onSuggestOther: () => _proposeMeetup(chat)),
            ];
            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => rows[rows.length - 1 - i],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Propose a meetup',
                          icon: const Icon(Icons.event_available, color: AppColors.teal),
                          onPressed: () => _proposeMeetup(chat),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (t) => _send(chat, t),
                            decoration: const InputDecoration(labelText: 'Message'),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Send message',
                          icon: const Icon(Icons.send_rounded, color: AppColors.teal),
                          onPressed: () => _send(chat, _controller.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ItemStrip extends StatelessWidget {
  final Item item;
  const _ItemStrip({required this.item});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: categoryTint(item.category), child: Icon(categoryIcon(item.category), color: AppColors.teal)),
            const SizedBox(width: 12),
            Expanded(child: Text(item.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.ink))),
            TypeTag(item),
          ],
        ),
      );
}

class _Bubble extends StatelessWidget {
  final Msg msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width * 0.75;
    final maxWidth = screenWidth > 520 ? 520.0 : screenWidth;
    return Align(
      alignment: msg.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: msg.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Semantics(
            container: true,
            label: '${msg.mine ? 'You' : 'Owner'}: ${msg.text}',
            excludeSemantics: true,
            child: Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: msg.mine ? AppColors.teal : Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Text(msg.text, style: TextStyle(color: msg.mine ? Colors.white : AppColors.ink)),
            ),
          ),
          if (msg.simulated)
            const Padding(
              padding: EdgeInsets.only(top: 2, left: 4),
              child: Text('Simulated reply (demo)', style: TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            ),
        ],
      ),
    );
  }
}

class _MeetupCard extends StatelessWidget {
  final Chat chat;
  final VoidCallback onSuggestOther;
  const _MeetupCard({required this.chat, required this.onSuggestOther});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.marigold.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Meetup', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(chat.meetup!),
            const SizedBox(height: 8),
            if (chat.agreed)
              const Row(children: [Icon(Icons.check_circle, color: AppColors.teal), SizedBox(width: 6), Text('Marked as agreed')])
            else
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
                    onPressed: () => chatService.markMeetupAgreed(chat),
                    child: const Text('Mark as agreed'),
                  ),
                  TextButton(onPressed: onSuggestOther, child: const Text('Suggest another')),
                ],
              ),
          ],
        ),
      );
}