import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_models.dart';
import 'notification_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();

  String? get currentUserId => _auth.currentUser?.uid;

  /// Get or create a direct conversation between two users
  Future<Conversation> getOrCreateDirectConversation({
    required String otherUserId,
    required String otherUserName,
    String? restaurantId,
  }) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    // Check if conversation already exists
    final existingConversations = await _firestore
        .collection('conversations')
        .where('type', isEqualTo: 'direct')
        .where('participantIds', arrayContains: currentUserId)
        .get();

    Conversation? existingConversation;
    for (var doc in existingConversations.docs) {
      final data = doc.data();
      final participants = List<String>.from(data['participantIds'] ?? []);
      if (participants.contains(otherUserId) && participants.length == 2) {
        existingConversation = Conversation.fromFirestore(doc);
        break;
      }
    }

    if (existingConversation != null) {
      return existingConversation;
    }

    // Create new conversation
    final conversationRef = _firestore.collection('conversations').doc();
    final now = DateTime.now();

    final conversation = Conversation(
      conversationId: conversationRef.id,
      participantIds: [currentUserId!, otherUserId],
      participantNames: {
        currentUserId!: _auth.currentUser?.displayName ?? 'Moi',
        otherUserId: otherUserName,
      },
      lastMessage: null,
      lastMessageTime: now,
      unreadCounts: {otherUserId: true},
      type: 'direct',
      restaurantId: restaurantId,
      createdAt: now,
    );

    await conversationRef.set(conversation.toMap());
    return conversation;
  }

  /// Get user's conversations stream
  Stream<List<Conversation>> getUserConversations() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Conversation.fromFirestore(doc))
            .toList());
  }

  /// Send a message
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String text,
    String? imageUrl,
    Map<String, dynamic>? metadata,
  }) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    final messageRef = _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc();
    final now = DateTime.now();

    final message = ChatMessage(
      messageId: messageRef.id,
      conversationId: conversationId,
      senderId: currentUserId!,
      text: text,
      timestamp: now,
      isRead: false,
      imageUrl: imageUrl,
      metadata: metadata,
    );

    // Add message to messages subcollection
    await messageRef.set(message.toMap());

    // Update conversation's last message
    await _firestore.collection('conversations').doc(conversationId).update({
      'lastMessage': text,
      'lastMessageTime': Timestamp.fromDate(now),
    });

    // Get other participants and send notifications
    final conversationDoc =
        await _firestore.collection('conversations').doc(conversationId).get();
    final conversation = Conversation.fromFirestore(conversationDoc);

    for (final participantId in conversation.participantIds) {
      if (participantId != currentUserId) {
        // Mark as unread for other participants
        await _firestore
            .collection('conversations')
            .doc(conversationId)
            .update({
          'unreadCounts.$participantId': true,
        });

        // Send notification
        await _notificationService.notifyNewMessage(
          userId: participantId,
          senderName: _auth.currentUser?.displayName ?? 'Un utilisateur',
          messagePreview:
              text.length > 50 ? '${text.substring(0, 50)}...' : text,
        );
      }
    }

    return message;
  }

  /// Get messages stream for a conversation
  Stream<List<ChatMessage>> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromFirestore(doc))
            .toList());
  }

  /// Mark message as read
  Future<void> markMessageAsRead(
      String conversationId, String messageId) async {
    if (currentUserId == null) return;

    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .update({'isRead': true});

    // Remove unread count
    await _firestore.collection('conversations').doc(conversationId).update({
      'unreadCounts.$currentUserId': false,
    });
  }

  /// Mark all messages in conversation as read
  Future<void> markConversationAsRead(String conversationId) async {
    if (currentUserId == null) return;

    final unreadMessages = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .where('senderId', isNotEqualTo: currentUserId)
        .get();

    final batch = _firestore.batch();
    for (var doc in unreadMessages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();

    // Remove unread count
    await _firestore.collection('conversations').doc(conversationId).update({
      'unreadCounts.$currentUserId': false,
    });
  }

  /// Update typing indicator
  Future<void> updateTypingIndicator({
    required String conversationId,
    required bool isTyping,
  }) async {
    if (currentUserId == null) return;

    if (isTyping) {
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('typing')
          .doc(currentUserId)
          .set({
        'userId': currentUserId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('typing')
          .doc(currentUserId)
          .delete();
    }
  }

  /// Get typing indicators stream
  Stream<List<String>> getTypingIndicators(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('typing')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data()['userId'] as String)
            .where((userId) => userId != currentUserId)
            .toList());
  }

  /// Delete a message
  Future<void> deleteMessage(String conversationId, String messageId) async {
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  /// Delete a conversation
  Future<void> deleteConversation(String conversationId) async {
    // Delete all messages first
    final messages = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .get();

    final batch = _firestore.batch();
    for (var doc in messages.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // Delete conversation
    await _firestore.collection('conversations').doc(conversationId).delete();
  }

  /// Search conversations by participant name
  Future<List<Conversation>> searchConversations(String query) async {
    if (currentUserId == null) return [];

    final conversations = await _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .get();

    final lowerQuery = query.toLowerCase();
    return conversations.docs
        .map((doc) => Conversation.fromFirestore(doc))
        .where((conv) {
      final otherName =
          conv.getOtherParticipantName(currentUserId!)?.toLowerCase() ?? '';
      return otherName.contains(lowerQuery);
    }).toList();
  }

  /// Get unread messages count
  Stream<int> getUnreadMessagesCount() {
    if (currentUserId == null) {
      return Stream.value(0);
    }

    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .snapshots()
        .map((snapshot) {
      int count = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final unreadCounts = data['unreadCounts'] as Map<String, dynamic>?;
        if (unreadCounts?[currentUserId] == true) {
          count++;
        }
      }
      return count;
    });
  }
}
