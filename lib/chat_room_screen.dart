import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';
import 'chat_models.dart';
import 'chat_service.dart';

class ChatRoomScreen extends StatefulWidget {
  final Conversation conversation;

  const ChatRoomScreen({super.key, required this.conversation});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _chatService.updateTypingIndicator(
      conversationId: widget.conversation.conversationId,
      isTyping: false,
    );
    super.dispose();
  }

  Future<void> _markAsRead() async {
    await _chatService.markConversationAsRead(widget.conversation.conversationId);
  }

  void _onTextChanged(String text) {
    setState(() => _isTyping = text.isNotEmpty);
    _chatService.updateTypingIndicator(
      conversationId: widget.conversation.conversationId,
      isTyping: _isTyping,
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }

    try {
      await _chatService.sendMessage(
        conversationId: widget.conversation.conversationId,
        text: text,
      );

      _messageController.clear();
      setState(() => _isTyping = false);
      _chatService.updateTypingIndicator(
        conversationId: widget.conversation.conversationId,
        isTyping: false,
      );

      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: AppColors.brandDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final otherName = widget.conversation
            .getOtherParticipantName(_chatService.currentUserId ?? '') ??
        'Utilisateur';

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.brandPrimarySoft,
              child: Text(
                otherName.isEmpty ? '?' : otherName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brandPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  StreamBuilder<List<String>>(
                    stream: _chatService.getTypingIndicators(
                      widget.conversation.conversationId,
                    ),
                    builder: (context, snapshot) {
                      final isOtherTyping = snapshot.data?.isNotEmpty ?? false;
                      return Text(
                        isOtherTyping ? 'En train d ecrire...' : 'Conversation active',
                        style: AppTextStyles.metaSmall,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatService.getMessages(widget.conversation.conversationId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.brandPrimary,
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final messages = snapshot.data!;
                for (final message in messages) {
                  if (message.senderId != _chatService.currentUserId &&
                      !message.isRead) {
                    _chatService.markMessageAsRead(
                      widget.conversation.conversationId,
                      message.messageId,
                    );
                  }
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == _chatService.currentUserId;
                    final showDateSeparator = index == messages.length - 1 ||
                        DateFormat('dd/MM/yyyy').format(message.timestamp) !=
                            DateFormat('dd/MM/yyyy')
                                .format(messages[index + 1].timestamp);

                    return Column(
                      children: [
                        if (showDateSeparator) ...[
                          _buildDateSeparator(message.timestamp),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        _buildMessageBubble(message, isMe),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.forum_outlined,
            size: 60,
            color: AppColors.brandMuted,
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            'Aucun message pour le moment',
            style: AppTextStyles.sectionTitle,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Envoyez le premier message pour lancer une conversation fluide et directe.',
            style: AppTextStyles.meta,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    String label;
    if (difference.inDays == 0) {
      label = 'Aujourd hui';
    } else if (difference.inDays == 1) {
      label = 'Hier';
    } else {
      label = DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(timestamp);
    }

    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.brandLine)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(label, style: AppTextStyles.metaSmall),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.brandLine)),
      ],
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.74,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          gradient: isMe ? AppGradients.cta : null,
          color: isMe ? null : AppColors.brandSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: isMe ? null : Border.all(color: AppColors.brandLine),
          boxShadow: AppShadows.input,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: isMe ? Colors.white : AppColors.brandInk,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(message.timestamp),
                  style: TextStyle(
                    fontSize: 11,
                    color: isMe ? Colors.white70 : AppColors.brandMuted,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                    size: 16,
                    color: message.isRead ? Colors.white : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.brandSurface,
        border: const Border(top: BorderSide(color: AppColors.brandLine)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: TextField(
                  controller: _messageController,
                  onChanged: _onTextChanged,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'Votre message...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.cta,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
