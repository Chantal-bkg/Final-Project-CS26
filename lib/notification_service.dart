import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  Future<void> initialize() async {
    // Request permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Initialize local notifications
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    // Get FCM token
    String? token = await _messaging.getToken();
    print('FCM Token: $token');

    // Save token to Firestore for push notifications
    if (currentUserId != null && token != null) {
      await _firestore.collection('users').doc(currentUserId).update({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Listen to token refresh
    _messaging.onTokenRefresh.listen((newToken) async {
      print('FCM Token refreshed: $newToken');
      if (currentUserId != null) {
        await _firestore.collection('users').doc(currentUserId).update({
          'fcmToken': newToken,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Received foreground message: ${message.notification?.title}');

    // Show local notification
    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Nouvelle notification',
      message.notification?.body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'dumunifaso_channel',
          'DumuniFaso Notifications',
          channelDescription: 'Notifications pour DumuniFaso',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data.toString(),
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.data}');
    // Handle navigation based on notification type
    final notificationType = message.data['type'];
    final notificationId = message.data['notificationId'];

    if (notificationId != null) {
      // Mark as read
      markNotificationAsRead(notificationId);
    }
  }

  // Save notification to Firestore
  Future<void> saveNotification({
    required String userId,
    required String title,
    required String body,
    required String type, // 'reservation', 'promotion', 'tutorial', 'chat'
    String? imageUrl,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notificationRef = _firestore.collection('notifications').doc();

      await notificationRef.set({
        'notificationId': notificationRef.id,
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'imageUrl': imageUrl,
        'metadata': metadata ?? {},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Send push notification
      await _sendPushNotification(
        userId: userId,
        title: title,
        body: body,
        data: {
          'type': type,
          'notificationId': notificationRef.id,
          ...metadata ?? {},
        },
      );
    } catch (e) {
      print('Error saving notification: $e');
    }
  }

  // Send push notification via Firebase Cloud Messaging
  Future<void> _sendPushNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Get user's FCM token
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final fcmToken = userDoc.data()?['fcmToken'] as String?;

      if (fcmToken == null) {
        print('No FCM token for user $userId');
        return;
      }

      // In a real app, you would call your backend server to send the notification
      // This is a simplified version - in production, use Cloud Functions or a backend
      print('Would send push notification to $fcmToken: $title - $body');

      // For now, just show local notification if user is logged in
      if (currentUserId == userId) {
        await _localNotifications.show(
          DateTime.now().millisecond,
          title,
          body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'dumunifaso_channel',
              'DumuniFaso Notifications',
              channelDescription: 'Notifications pour DumuniFaso',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
            ),
          ),
          payload: data.toString(),
        );
      }
    } catch (e) {
      print('Error sending push notification: $e');
    }
  }

  // Get user's notifications stream
  Stream<List<Map<String, dynamic>>> getUserNotifications() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {...data, 'documentId': doc.id};
            }).toList());
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllNotificationsAsRead() async {
    try {
      if (currentUserId == null) return;

      final unreadNotifications = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in unreadNotifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
    }
  }

  // Get unread count
  Stream<int> getUnreadCount() {
    if (currentUserId == null) {
      return Stream.value(0);
    }

    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Notification templates
  Future<void> notifyNewReservation({
    required String userId,
    required String restaurantName,
    required String date,
    required String time,
    required int guests,
  }) async {
    await saveNotification(
      userId: userId,
      title: 'Réservation confirmée',
      body:
          'Votre réservation au $restaurantName est confirmée pour le $date à $time ($guests personnes)',
      type: 'reservation',
      metadata: {
        'restaurantName': restaurantName,
        'date': date,
        'time': time,
        'guests': guests,
      },
    );
  }

  Future<void> notifyPromotion({
    required String userId,
    required String restaurantName,
    required String promotionText,
  }) async {
    await saveNotification(
      userId: userId,
      title: 'Promotion spéciale',
      body: '$restaurantName: $promotionText',
      type: 'promotion',
      metadata: {
        'restaurantName': restaurantName,
        'promotion': promotionText,
      },
    );
  }

  Future<void> notifyNewTutorial({
    required String userId,
    required String tutorialTitle,
    required String formateurName,
  }) async {
    await saveNotification(
      userId: userId,
      title: 'Nouveau tutoriel disponible',
      body: '$formateurName a publié un nouveau tutoriel: $tutorialTitle',
      type: 'tutorial',
      metadata: {
        'tutorialTitle': tutorialTitle,
        'formateurName': formateurName,
      },
    );
  }

  Future<void> notifyNewMessage({
    required String userId,
    required String senderName,
    required String messagePreview,
  }) async {
    await saveNotification(
      userId: userId,
      title: 'Nouveau message',
      body: '$senderName: $messagePreview',
      type: 'chat',
      metadata: {
        'senderName': senderName,
        'messagePreview': messagePreview,
      },
    );
  }
}
