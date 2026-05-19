import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String messageId;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isRead;
  final String? imageUrl;
  final Map<String, dynamic>? metadata;

  ChatMessage({
    required this.messageId,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isRead = false,
    this.imageUrl,
    this.metadata,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      messageId: doc.id,
      conversationId: data['conversationId'] ?? '',
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isRead: data['isRead'] ?? false,
      imageUrl: data['imageUrl'],
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'imageUrl': imageUrl,
      'metadata': metadata,
    };
  }

  ChatMessage copyWith({
    String? messageId,
    String? conversationId,
    String? senderId,
    String? text,
    DateTime? timestamp,
    bool? isRead,
    String? imageUrl,
    Map<String, dynamic>? metadata,
  }) {
    return ChatMessage(
      messageId: messageId ?? this.messageId,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
    );
  }
}

class Conversation {
  final String conversationId;
  final List<String> participantIds;
  final Map<String, String> participantNames; // userId -> name
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final Map<String, bool> unreadCounts; // userId -> count
  final String? type; // 'direct' or 'group'
  final String? restaurantId;
  final DateTime createdAt;

  Conversation({
    required this.conversationId,
    required this.participantIds,
    required this.participantNames,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCounts = const {},
    this.type = 'direct',
    this.restaurantId,
    required this.createdAt,
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Conversation(
      conversationId: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      participantNames:
          Map<String, String>.from(data['participantNames'] ?? {}),
      lastMessage: data['lastMessage'],
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate(),
      unreadCounts: Map<String, bool>.from(data['unreadCounts'] ?? {}),
      type: data['type'] ?? 'direct',
      restaurantId: data['restaurantId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'participantIds': participantIds,
      'participantNames': participantNames,
      'lastMessage': lastMessage,
      'lastMessageTime':
          lastMessageTime != null ? Timestamp.fromDate(lastMessageTime!) : null,
      'unreadCounts': unreadCounts,
      'type': type,
      'restaurantId': restaurantId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Conversation copyWith({
    String? conversationId,
    List<String>? participantIds,
    Map<String, String>? participantNames,
    String? lastMessage,
    DateTime? lastMessageTime,
    Map<String, bool>? unreadCounts,
    String? type,
    String? restaurantId,
    DateTime? createdAt,
  }) {
    return Conversation(
      conversationId: conversationId ?? this.conversationId,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      type: type ?? this.type,
      restaurantId: restaurantId ?? this.restaurantId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get the other participant's ID (for direct conversations)
  String? getOtherParticipantId(String currentUserId) {
    if (type == 'direct' && participantIds.length == 2) {
      return participantIds.firstWhere(
        (id) => id != currentUserId,
        orElse: () => '',
      );
    }
    return null;
  }

  /// Get the other participant's name (for direct conversations)
  String? getOtherParticipantName(String currentUserId) {
    final otherId = getOtherParticipantId(currentUserId);
    if (otherId != null && otherId.isNotEmpty) {
      return participantNames[otherId];
    }
    return null;
  }
}

class TypingIndicator {
  final String conversationId;
  final String userId;
  final DateTime timestamp;

  TypingIndicator({
    required this.conversationId,
    required this.userId,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'userId': userId,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
