import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_access.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  String _filter = 'Toutes';

  @override
  Widget build(BuildContext context) {
    if (!AppAccess.isSignedIn) {
      return Scaffold(
        backgroundColor: AppColors.brandCanvas,
        appBar: AppBar(title: const Text('Notifications')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: AuthRequiredView(
            title: 'Notifications reservees aux membres',
            message:
                'Connectez-vous pour suivre vos confirmations, messages et actualites importantes.',
            icon: Icons.notifications_off_outlined,
          ),
        ),
      );
    }

    return DumuniScaffold(
      title: 'Notifications',
      actions: [
        StreamBuilder<int>(
          stream: _notificationService.getUnreadCount(),
          builder: (context, snapshot) {
            final unreadCount = snapshot.data ?? 0;
            if (unreadCount == 0) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: 'Tout marquer comme lu',
              icon: const Icon(Icons.done_all_rounded),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await _notificationService.markAllNotificationsAsRead();
                if (!mounted) {
                  return;
                }
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Toutes les notifications sont maintenant lues'),
                    backgroundColor: AppColors.brandLeaf,
                  ),
                );
              },
            );
          },
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DumuniFilterChips(
              options: const ['Toutes', 'Non lues', 'Lues'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _notificationService.getUserNotifications(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DumuniSkeletonList(itemCount: 4);
                }

                final notifications = _applyFilter(snapshot.data ?? const []);
                if (notifications.isEmpty) {
                  return DumuniEmptyState(
                    icon: _filter == 'Non lues'
                        ? Icons.mark_email_read_outlined
                        : Icons.notifications_none_rounded,
                    title: _filter == 'Non lues'
                        ? 'Aucune notification non lue'
                        : 'Aucune notification',
                    message: _filter == 'Non lues'
                        ? 'Vous etes a jour. Les nouvelles alertes apparaitront ici.'
                        : 'Vos confirmations, messages et activites importantes seront regroupes ici.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _buildNotificationCard(notifications[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _applyFilter(List<Map<String, dynamic>> items) {
    switch (_filter) {
      case 'Non lues':
        return items.where((n) => !(n['isRead'] ?? false)).toList();
      case 'Lues':
        return items.where((n) => n['isRead'] ?? false).toList();
      default:
        return items;
    }
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final isRead = notification['isRead'] ?? false;
    final type = (notification['type'] ?? 'general').toString();
    final meta = _metaFor(type);
    final timestamp = (notification['createdAt'] as Timestamp?)?.toDate();

    return Dismissible(
      key: Key(notification['documentId'].toString()),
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
        await _notificationService.deleteNotification(
          notification['documentId'].toString(),
        );
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification supprimee'),
            backgroundColor: AppColors.brandGold,
          ),
        );
      },
      child: DumuniCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () async {
            if (!isRead) {
              await _notificationService.markNotificationAsRead(
                notification['documentId'].toString(),
              );
            }
            _handleNotificationTap(notification);
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: meta.background,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(meta.icon, color: meta.color, size: 22),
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
                              (notification['title'] ?? 'Notification').toString(),
                              style: isRead
                                  ? AppTextStyles.subtitle
                                  : AppTextStyles.subtitle.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.brandPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        (notification['body'] ?? '').toString(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.brandMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: AppColors.brandMuted,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            timestamp == null ? 'A l instant' : _formatDate(timestamp),
                            style: AppTextStyles.metaSmall,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: meta.background,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              meta.label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: meta.color,
                              ),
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
        ),
      ),
    );
  }

  _NotificationMeta _metaFor(String type) {
    switch (type) {
      case 'reservation':
        return const _NotificationMeta(
          icon: Icons.event_note_rounded,
          label: 'Reservation',
          color: AppColors.brandInfo,
          background: AppColors.brandInfoSoft,
        );
      case 'promotion':
        return const _NotificationMeta(
          icon: Icons.local_offer_rounded,
          label: 'Promotion',
          color: AppColors.brandGold,
          background: AppColors.brandPrimarySoft,
        );
      case 'tutorial':
        return const _NotificationMeta(
          icon: Icons.school_rounded,
          label: 'Tutoriel',
          color: AppColors.brandLeaf,
          background: AppColors.brandLeafSoft,
        );
      case 'chat':
        return const _NotificationMeta(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Message',
          color: AppColors.brandPrimaryDark,
          background: AppColors.brandPrimarySoft,
        );
      default:
        return const _NotificationMeta(
          icon: Icons.notifications_active_rounded,
          label: 'General',
          color: AppColors.brandPrimary,
          background: AppColors.brandPrimarySoft,
        );
    }
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) {
      return 'A l instant';
    }
    if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    }
    if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    }
    if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} j';
    }
    return DateFormat('dd MMM', 'fr_FR').format(date);
  }

  void _handleNotificationTap(Map<String, dynamic> notification) {
    final type = notification['type'];
    final metadata = notification['metadata'] as Map<String, dynamic>?;

    switch (type) {
      case 'reservation':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reservation: ${(metadata?['restaurantName'] ?? 'Restaurant').toString()}',
            ),
            backgroundColor: AppColors.brandInfo,
          ),
        );
        break;
      default:
        break;
    }
  }
}

class _NotificationMeta {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  const _NotificationMeta({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });
}
