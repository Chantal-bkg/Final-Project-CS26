import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_access.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'chat_models.dart';
import 'chat_room_screen.dart';
import 'chat_service.dart';
import 'restaurants_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _searchController = TextEditingController();
  List<Conversation> _allConversations = [];
  List<Conversation> _filteredConversations = [];
  bool _isSearching = false;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final userId = _chatService.currentUserId;
    if (userId == null) {
      return;
    }
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (doc.exists && mounted) {
      setState(() => _userRole = doc.data()?['role']?.toString());
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _isSearching = _searchController.text.isNotEmpty;
      if (_isSearching) {
        final query = _searchController.text.toLowerCase();
        _filteredConversations = _allConversations.where((conv) {
          final otherName = conv
                  .getOtherParticipantName(_chatService.currentUserId ?? '')
                  ?.toLowerCase() ??
              '';
          return otherName.contains(query);
        }).toList();
      } else {
        _filteredConversations = _allConversations;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!AppAccess.isSignedIn) {
      return Scaffold(
        backgroundColor: AppColors.brandCanvas,
        appBar: AppBar(title: const Text('Messages')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: AuthRequiredView(
            title: 'Messages reserves aux membres',
            message:
                'Connectez-vous pour discuter avec les restaurants, poser des questions et suivre vos echanges.',
            icon: Icons.chat_bubble_outline_rounded,
          ),
        ),
      );
    }

    return DumuniScaffold(
      title: _isSearching ? 'Rechercher' : 'Messages',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DumuniSearchBar(
              controller: _searchController,
              hintText: 'Rechercher une conversation...',
              onChanged: (_) {},
              onClear: () => _searchController.clear(),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Conversation>>(
              stream: _chatService.getUserConversations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DumuniSkeletonList(itemCount: 5);
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                _allConversations = snapshot.data!;
                final conversations =
                    _isSearching ? _filteredConversations : _allConversations;
                if (conversations.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: conversations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _buildConversationTile(conversations[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewConversationDialog,
        backgroundColor: AppColors.brandPrimary,
        icon: const Icon(Icons.add_comment_rounded, color: Colors.white),
        label: const Text(
          'Nouveau',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return DumuniEmptyState(
      icon: Icons.mark_chat_unread_outlined,
      title: _isSearching ? 'Aucun resultat' : 'Aucune conversation',
      message: _isSearching
          ? 'Essayez un autre nom ou relancez un echange avec un restaurant.'
          : 'Vos conversations avec les restaurants et partenaires apparaitront ici.',
      actionLabel: 'Explorer',
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RestaurantsScreen()),
        );
      },
    );
  }

  Widget _buildConversationTile(Conversation conversation) {
    final otherName = conversation
            .getOtherParticipantName(_chatService.currentUserId ?? '') ??
        'Utilisateur';
    final lastMessage = conversation.lastMessage ?? 'Aucun message';
    final lastMessageTime = conversation.lastMessageTime;
    final isUnread =
        conversation.unreadCounts[_chatService.currentUserId] ?? false;

    return Dismissible(
      key: Key(conversation.conversationId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.brandDanger,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        await _chatService.deleteConversation(conversation.conversationId);
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conversation supprimee'),
            backgroundColor: AppColors.brandGold,
          ),
        );
      },
      child: DumuniCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatRoomScreen(conversation: conversation),
            ),
          );
        },
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.brandPrimarySoft,
              child: Text(
                otherName.isEmpty ? '?' : otherName[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 20,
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          otherName,
                          style: isUnread
                              ? AppTextStyles.subtitle.copyWith(
                                  fontWeight: FontWeight.w800,
                                )
                              : AppTextStyles.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (lastMessageTime != null)
                        Text(
                          _formatDate(lastMessageTime),
                          style: AppTextStyles.metaSmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.brandPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          lastMessage,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isUnread
                                ? AppColors.brandInk
                                : AppColors.brandMuted,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) {
      return 'A l instant';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}h';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}j';
    }
    return DateFormat('dd MMM', 'fr_FR').format(date);
  }

  void _showNewConversationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau message'),
        content: Text(
          _userRole == 'restaurant'
              ? 'Les conversations se lancent depuis les profils clients et les reservations.'
              : 'Ouvrez une fiche restaurant pour demarrer une discussion contextualisee.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RestaurantsScreen()),
              );
            },
            child: const Text('Explorer'),
          ),
        ],
      ),
    );
  }
}
