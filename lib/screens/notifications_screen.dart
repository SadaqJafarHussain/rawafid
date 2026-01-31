import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/notification_provider.dart';
import 'package:rawafid/screens/news_details_from_id_screen.dart';
import 'package:rawafid/screens/book_details_from_id_screen.dart';
import 'package:rawafid/screens/research_details_from_id_screen.dart';
import 'package:sizer/sizer.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark, 
      appBar: AppBar(
        title: Text(
          'الإشعارات',
          style: TextStyle(
            color: AppTheme.textLight,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        backgroundColor: AppTheme.primaryNavy,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              if (notifProvider.notifications.isEmpty) {
                return SizedBox.shrink();
              }
              return PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: AppTheme.primaryGold),
                color: AppTheme.cardBackground,
                onSelected: (value) async {
                  if (value == 'mark_all_read') {
                    await notifProvider.markAllAsRead();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم وضع علامة مقروء على جميع الإشعارات',
                          style: TextStyle(fontFamily: 'Cairo'),
                        ),
                        backgroundColor: AppTheme.primaryGold,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } else if (value == 'clear_all') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: AppTheme.cardBackground,
                        title: Text(
                          'حذف جميع الإشعارات',
                          style: TextStyle(
                            color: AppTheme.textLight,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text(
                          'هل أنت متأكد من حذف جميع الإشعارات؟',
                          style: TextStyle(
                            color: AppTheme.textGray,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(
                              'إلغاء',
                              style: TextStyle(
                                color: AppTheme.textGray,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(
                              'حذف',
                              style: TextStyle(
                                color: Colors.red,
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await notifProvider.clearAll();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'تم حذف جميع الإشعارات',
                            style: TextStyle(fontFamily: 'Cairo'),
                          ),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'mark_all_read',
                    child: Row(
                      children: [
                        Icon(Icons.done_all, size: 20, color: AppTheme.primaryGold),
                        SizedBox(width: 10),
                        Text(
                          'وضع علامة مقروء على الكل',
                          style: TextStyle(
                            color: AppTheme.textLight,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'clear_all',
                    child: Row(
                      children: [
                        Icon(Icons.delete_sweep, size: 20, color: Colors.red),
                        SizedBox(width: 10),
                        Text(
                          'حذف الكل',
                          style: TextStyle(
                            color: Colors.red,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notifProvider, _) {
          if (notifProvider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 80,
                    color: AppTheme.primaryGold.withOpacity(0.3),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد إشعارات',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: AppTheme.textGray,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(vertical: 8),
            itemCount: notifProvider.notifications.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: AppTheme.primaryGold.withOpacity(0.1),
            ),
            itemBuilder: (context, index) {
              final notification = notifProvider.notifications[index];
              return _buildNotificationItem(context, notification, notifProvider);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    NotificationItem notification,
    NotificationProvider provider,
  ) {
    // Simple date formatting without intl package
    final date = notification.timestamp;
    final formattedDate = '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade700, Colors.red.shade900],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 28),
            SizedBox(width: 8),
            Text(
              'حذف',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (direction) {
        provider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم حذف الإشعار',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: InkWell(
        onTap: () {
          provider.markAsRead(notification.id);
          _navigateToContent(context, notification);
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: notification.isRead
              ? null
              : LinearGradient(
                  colors: [
                    AppTheme.cardBackground,
                    AppTheme.primaryGold.withOpacity(0.05),
                  ],
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                ),
            color: notification.isRead ? AppTheme.backgroundDark : null,
            border: Border(
              right: BorderSide(
                color: notification.isRead
                  ? Colors.transparent
                  : AppTheme.primaryGold,
                width: 3,
              ),
            ),
          ),
          padding: EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification icon based on type
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: notification.isRead
                    ? null
                    : LinearGradient(
                        colors: [
                          _getIconColor(notification.type).withOpacity(0.2),
                          _getIconColor(notification.type).withOpacity(0.1),
                        ],
                      ),
                  color: notification.isRead
                    ? _getIconColor(notification.type).withOpacity(0.1)
                    : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getIconColor(notification.type).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  _getIcon(notification.type),
                  color: _getIconColor(notification.type),
                  size: 24,
                ),
              ),
              SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Unread indicator
                        if (!notification.isRead)
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              gradient: AppTheme.goldGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryGold.withOpacity(0.5),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        // Title
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              color: notification.isRead
                                ? AppTheme.textLight
                                : AppTheme.textLight,
                              fontFamily: 'Cairo',
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Text(
                      notification.body,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppTheme.textGray,
                        fontFamily: 'Cairo',
                        height: 1.5,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: AppTheme.primaryGold.withOpacity(0.7),
                        ),
                        SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppTheme.primaryGold.withOpacity(0.7),
                            fontFamily: 'Cairo',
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
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'news':
        return Icons.article;
      case 'book':
        return Icons.menu_book;
      case 'research':
        return Icons.description;
      default:
        return Icons.notifications;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'news':
        return AppTheme.primaryGold;
      case 'book':
        return AppTheme.lightGold;
      case 'research':
        return AppTheme.lightGold; // Lighter gold variant
      default:
        return AppTheme.textGray;
    }
  }

  void _navigateToContent(BuildContext context, NotificationItem notification) {
    if (notification.contentId == null) return;

    Widget? destination;

    switch (notification.type) {
      case 'news':
        destination = NewsDetailsFromIdScreen(newsId: notification.contentId!);
        break;
      case 'book':
        destination = BookDetailsFromIdScreen(bookId: notification.contentId!);
        break;
      case 'research':
        destination = ResearchDetailsFromIdScreen(researchId: notification.contentId!);
        break;
    }

    if (destination != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => destination!),
      );
    }
  }
}
