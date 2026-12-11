import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/category_style.dart';
import '../../models/conversation.dart';
import '../../models/item.dart';
import '../../models/message.dart';
import '../../services/chat_service.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/type_tag.dart';

class ChatScreen extends StatefulWidget {
  final Item item;
  final Conversation? conversation;
  final String? otherName;
  const ChatScreen({super.key, required this.item, this.conversation, this.otherName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  Conversation? _conversation;
  Stream<List<Message>>? _messages;
  StreamSubscription<Conversation?>? _chatSub;
  String? _error;
  bool _sending = false;
  final Map<String, Message> _sent = {};

  String get _otherName => widget.otherName ?? widget.item.ownerName;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    _error = null;
    final Conversation convo;
    final known = widget.conversation;
    if (known != null) {
      convo = known;
    } else {
      final result = await chatService.openConversation(widget.item);
      if (!mounted) return;
      final made = result.conversation;
      if (made == null) {
        setState(() => _error = result.error ?? 'Something went wrong. Please try again.');
        return;
      }
      convo = made;
    }
    _chatSub?.cancel();
    setState(() {
      _conversation = convo;
      _messages = chatService.watchMessages(convo.id);
    });
    _chatSub = chatService.watchConversation(convo.id).listen(
      (fresh) {
        if (fresh != null && mounted) setState(() => _conversation = fresh);
      },
      onError: (_) {},
    );
  }

  void _retry() {
    setState(() => _error = null);
    _open();
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<bool> _post(String body) async {
    final convo = _conversation;
    if (convo == null) return false;
    final result = await chatService.sendMessage(convo.id, body);
    if (!mounted) return result.error == null;
    final saved = result.message;
    if (saved != null) setState(() => _sent[saved.id] = saved);
    final error = result.error;
    if (error != null) _snack(error);
    return error == null;
  }

  Future<void> _send(String text) async {
    final body = text.trim();
    if (body.isEmpty || _sending || _conversation == null) return;
    setState(() => _sending = true);
    _controller.clear();
    final ok = await _post(body);
    if (!mounted) return;
    if (!ok) _controller.text = body; // keep what they typed
    setState(() => _sending = false);
  }

  Future<void> _proposeMeetup() async {
    final convo = _conversation;
    if (convo == null) return;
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
    final details = '$spot, ${date.month}/${date.day}/${date.year} at ${time.format(context)}';
    final result = await chatService.proposeMeetup(convo, details);
    if (!mounted) return;
    final updated = result.conversation;
    if (updated == null) {
      _snack(result.error ?? 'Something went wrong. Please try again.');
      return;
    }
    setState(() => _conversation = updated);
    await _post('Meetup proposed: $details');
  }

  Future<void> _agreeMeetup() async {
    final convo = _conversation;
    if (convo == null) return;
    final result = await chatService.agreeMeetup(convo);
    if (!mounted) return;
    final updated = result.conversation;
    if (updated == null) {
      _snack(result.error ?? 'Something went wrong. Please try again.');
      return;
    }
    setState(() => _conversation = updated);
    await _post('Meetup agreed: ${updated.meetup ?? ''}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_otherName)),
      body: ContentWidth(maxWidth: 720, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyState(Icons.cloud_off, error),
            FilledButton(onPressed: _retry, child: const Text('Try again')),
          ],
        ),
      );
    }
    final convo = _conversation;
    final stream = _messages;
    if (convo == null || stream == null) return const Center(child: CircularProgressIndicator());
    final me = chatService.currentUserId;
    final isBuyer = convo.buyerId == me;

    return StreamBuilder<List<Message>>(
      stream: stream,
      builder: (context, snapshot) {
        final epoch = DateTime.fromMillisecondsSinceEpoch(0);
        final live = snapshot.data ?? const <Message>[];
        final liveIds = {for (final m in live) m.id};
        final messages = <Message>[
          ...live,
          ..._sent.values.where((m) => !liveIds.contains(m.id)),
        ]..sort((a, b) => (a.createdAt ?? epoch).compareTo(b.createdAt ?? epoch));

        final rows = <Widget>[
          _ItemStrip(item: widget.item),
          if (snapshot.hasError)
            const _Notice('Live updates are unavailable right now. Close and reopen this chat to refresh.'),
          if (messages.isEmpty && snapshot.connectionState != ConnectionState.waiting)
            isBuyer
                ? Align(
                    alignment: Alignment.centerRight,
                    child: ActionChip(
                      label: const Text('Is this still available?'),
                      onPressed: () => _send('Is this still available?'),
                    ),
                  )
                : const _Notice('No messages yet.'),
          for (final m in messages) _Bubble(message: m, mine: m.senderId == me, otherName: _otherName),
          if (convo.meetup != null)
            _MeetupCard(
              conversation: convo,
              proposedByMe: convo.meetupBy == me,
              otherName: _otherName,
              onAgree: _agreeMeetup,
              onSuggestOther: _proposeMeetup,
            ),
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
                      onPressed: _proposeMeetup,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                        onSubmitted: _send,
                        decoration: const InputDecoration(labelText: 'Message'),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Send message',
                      icon: const Icon(Icons.send_rounded, color: AppColors.teal),
                      onPressed: _sending ? null : () => _send(_controller.text),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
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

class _Notice extends StatelessWidget {
  final String text;
  const _Notice(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
      );
}

class _Bubble extends StatelessWidget {
  final Message message;
  final bool mine;
  final String otherName;
  const _Bubble({required this.message, required this.mine, required this.otherName});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width * 0.75;
    final maxWidth = screenWidth > 520 ? 520.0 : screenWidth;
    final sent = message.createdAt;
    final time = sent == null ? '' : TimeOfDay.fromDateTime(sent.toLocal()).format(context);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Semantics(
            container: true,
            label: '${mine ? 'You' : otherName}: ${message.body}${time.isEmpty ? '' : ', $time'}',
            excludeSemantics: true,
            child: Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: mine ? AppColors.teal : Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Text(message.body, style: TextStyle(color: mine ? Colors.white : AppColors.ink)),
            ),
          ),
          if (time.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
              child: Text(time, style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            ),
        ],
      ),
    );
  }
}

class _MeetupCard extends StatelessWidget {
  final Conversation conversation;
  final bool proposedByMe;
  final String otherName;
  final VoidCallback onAgree;
  final VoidCallback onSuggestOther;
  const _MeetupCard({
    required this.conversation,
    required this.proposedByMe,
    required this.otherName,
    required this.onAgree,
    required this.onSuggestOther,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.marigold.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Meetup', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(conversation.meetup ?? ''),
            const SizedBox(height: 8),
            if (conversation.meetupAgreed)
              const Row(children: [Icon(Icons.check_circle, color: AppColors.teal), SizedBox(width: 6), Text('Both agreed')])
            else if (proposedByMe)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text('Waiting for $otherName to agree.', style: const TextStyle(color: AppColors.inkMuted)),
                  TextButton(onPressed: onSuggestOther, child: const Text('Suggest another')),
                ],
              )
            else
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
                    onPressed: onAgree,
                    child: const Text('Agree'),
                  ),
                  TextButton(onPressed: onSuggestOther, child: const Text('Suggest another')),
                ],
              ),
          ],
        ),
      );
}