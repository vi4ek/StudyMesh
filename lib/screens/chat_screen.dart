import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/connection_banner.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final Group group;

  const ChatScreen({super.key, required this.group});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatProvider _chatProvider;
  final _scrollController = ScrollController();
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _chatProvider = context.read<ChatProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatProvider.openGroup(widget.group.id);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatProvider.closeGroup(widget.group.id);
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final messages = context.watch<ChatProvider>().messagesFor(widget.group.id);

    if (messages.length != _lastCount) {
      _lastCount = messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.group.name),
            Text(
              '${widget.group.memberIds.length} member${widget.group.memberIds.length == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Group info',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.groupInfo,
                arguments: widget.group,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectionBanner(),
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text('No messages yet. Start the discussion!'),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message.senderId == user?.uid;
                      return MessageBubble(
                        message: message,
                        isMe: isMe,
                        onRetry: () =>
                            context.read<ChatProvider>().retryMessage(message),
                      );
                    },
                  ),
          ),
          InputBar(
            onSend: (text) async {
              if (user == null) return;
              await context.read<ChatProvider>().sendMessage(
                    groupId: widget.group.id,
                    senderId: user.uid,
                    senderName: user.name,
                    text: text,
                  );
            },
          ),
        ],
      ),
    );
  }
}
