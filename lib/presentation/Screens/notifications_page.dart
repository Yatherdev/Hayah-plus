import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../Provider/notifications_provider.dart';
import '../../Model/notification_model.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';

/// صفحة الإشعارات
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationsProvider>(context, listen: false).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: CustomColors.COLOR_BACKGROUND,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: CustomColors.COLOR_PRIMARY,
        foregroundColor: CustomColors.COLOR_WHITE,
        elevation: 0,
        actions: [
          Consumer<NotificationsProvider>(
            builder: (context, provider, _) {
              if (provider.unreadCount > 0) {
                return TextButton.icon(
                  onPressed: () => _markAllAsRead(context, provider),
                  icon: const Icon(Icons.done_all, size: 20),
                  label: Text(
                    'تمييز الكل كمقروء',
                    style: TextStyle(
                      fontSize: Dimensions.fontSmall,
                      color: CustomColors.COLOR_WHITE,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<NotificationsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: CustomColors.COLOR_PRIMARY,
              ),
            );
          }

          if (provider.notifications.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => provider.refresh(),
            color: CustomColors.COLOR_PRIMARY,
            child: StreamBuilder<List<NotificationModel>>(
              stream: provider.getNotificationsStream(),
              builder: (context, snapshot) {
                final notifications = snapshot.data ?? provider.notifications;

                return ListView.separated(
                  padding: EdgeInsets.all(Dimensions.spaceM),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => SizedBox(height: Dimensions.spaceS),
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _NotificationCard(
                      notification: notification,
                      onTap: () => _onNotificationTap(context, notification, provider),
                      onDelete: () => _deleteNotification(context, notification, provider),
                    ).animate()
                        .fade(duration: 300.ms)
                        .slideX(begin: 0.1, end: 0, duration: 400.ms);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 80,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: Dimensions.sizedBoxH24),
          Text(
            'لا توجد إشعارات',
            style: TextStyle(
              fontSize: Dimensions.fontLarge,
              fontWeight: FontWeight.w600,
              color: CustomColors.COLOR_TEXT_SECONDARY,
            ),
          ),
          SizedBox(height: Dimensions.spaceS),
          Text(
            'ستظهر الإشعارات هنا عند وصولها',
            style: TextStyle(
              fontSize: Dimensions.fontRegular,
              color: CustomColors.COLOR_TEXT_SECONDARY,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _markAllAsRead(
    BuildContext context,
    NotificationsProvider provider,
  ) async {
    await provider.markAllAsRead();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تمييز جميع الإشعارات كمقروءة'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _onNotificationTap(
    BuildContext context,
    NotificationModel notification,
    NotificationsProvider provider,
  ) async {
    // تمييز كمقروء
    if (!notification.isRead) {
      await provider.markAsRead(notification.id);
    }

    // التنقل حسب نوع الإشعار
    // يمكن إضافة navigation logic هنا لاحقاً
  }

  Future<void> _deleteNotification(
    BuildContext context,
    NotificationModel notification,
    NotificationsProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الإشعار'),
        content: const Text('هل أنت متأكد من حذف هذا الإشعار؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: CustomColors.COLOR_ERROR,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await provider.deleteNotification(notification.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف الإشعار'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ: $e'),
              backgroundColor: CustomColors.COLOR_ERROR,
            ),
          );
        }
      }
    }
  }
}

/// كارت الإشعار
class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  Color _getTypeColor() {
    switch (notification.type) {
      case 'donation_request':
        return CustomColors.COLOR_PRIMARY;
      case 'donation_accepted':
        return CustomColors.COLOR_SUCCESS;
      case 'donation_update':
        return CustomColors.COLOR_WARNING;
      default:
        return CustomColors.COLOR_TEXT_SECONDARY;
    }
  }

  IconData _getTypeIcon() {
    switch (notification.type) {
      case 'donation_request':
        return Icons.bloodtype;
      case 'donation_accepted':
        return Icons.check_circle;
      case 'donation_update':
        return Icons.update;
      default:
        return Icons.info;
    }
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) {
          return 'الآن';
        }
        return 'منذ ${diff.inMinutes} دقيقة';
      }
      return 'منذ ${diff.inHours} ساعة';
    } else if (diff.inDays == 1) {
      return 'أمس';
    } else if (diff.inDays < 7) {
      return 'منذ ${diff.inDays} أيام';
    } else {
      return DateFormat('dd/MM/yyyy', 'ar').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getTypeColor();
    final typeIcon = _getTypeIcon();

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(right: Dimensions.spaceM),
        decoration: BoxDecoration(
          color: CustomColors.COLOR_ERROR_LIGHT,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
        ),
        child: const Icon(
          Icons.delete,
          color: CustomColors.COLOR_ERROR,
          size: 28,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Container(
            padding: EdgeInsets.all(Dimensions.spaceM),
            decoration: BoxDecoration(
              color: notification.isRead
                  ? CustomColors.COLOR_WHITE
                  : CustomColors.COLOR_PRIMARY.withOpacity(0.05),
              borderRadius: BorderRadius.circular(Dimensions.radiusM),
              border: Border.all(
                color: notification.isRead
                    ? CustomColors.COLOR_BORDER
                    : typeColor.withOpacity(0.3),
                width: notification.isRead ? 1 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // أيقونة النوع
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Dimensions.radiusS),
                  ),
                  child: Icon(
                    typeIcon,
                    color: typeColor,
                    size: Dimensions.iconM,
                  ),
                ),
                SizedBox(width: Dimensions.spaceM),
                // المحتوى
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // العنوان
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: Dimensions.fontMedium,
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                                color: CustomColors.COLOR_TEXT_PRIMARY,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: typeColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: Dimensions.spaceXXS),
                      // النص
                      Text(
                        notification.body,
                        style: TextStyle(
                          fontSize: Dimensions.fontRegular,
                          color: CustomColors.COLOR_TEXT_SECONDARY,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: Dimensions.spaceXS),
                      // الوقت
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: Dimensions.iconSizeXS,
                            color: CustomColors.COLOR_TEXT_SECONDARY,
                          ),
                          SizedBox(width: Dimensions.spaceXXS),
                          Text(
                            _formatTime(notification.createdAt),
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              color: CustomColors.COLOR_TEXT_SECONDARY,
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
}

