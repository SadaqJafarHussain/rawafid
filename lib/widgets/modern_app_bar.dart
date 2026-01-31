import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/notification_provider.dart';
import 'package:rawafid/screens/notifications_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:badges/badges.dart' as badges;

class ModernAppBar extends StatelessWidget {
  final String title;
  final bool showNotifications;
  final bool showBackButton;

  const ModernAppBar({
    Key? key,
    required this.title,
    this.showNotifications = true, // Changed to true by default
    this.showBackButton = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.primaryNavy,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: EdgeInsets.only(bottom: 12),
        title: Text(
          title,
          style: TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.navyGradient,
            border: Border(
              bottom: BorderSide(
                color: AppTheme.primaryGold.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 40),
                child: Image.asset(
                  "assets/images/rwafid.png",
                  color: AppTheme.primaryGold,
                  height: 45,
                ),
              ),
            ),
          ),
        ),
      ),
      leading: showBackButton
          ? IconButton(
              icon: Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.primaryGold,
                size: 28,
              ),
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
      actions: [
        if (showNotifications)
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: badges.Badge(
                  showBadge: notifProvider.unreadCount > 0,
                  badgeContent: Text(
                    notifProvider.unreadCount > 99
                        ? '99+'
                        : notifProvider.unreadCount.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  badgeStyle: badges.BadgeStyle(
                    badgeColor: Colors.red,
                    padding: EdgeInsets.all(6),
                  ),
                  position: badges.BadgePosition.topEnd(top: 0, end: 3),
                  child: IconButton(
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: AppTheme.textLight,
                      size: 26,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(
                Icons.menu_rounded,
                color: AppTheme.primaryGold,
                size: 28,
              ),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            );
          },
        ),
        SizedBox(width: 8),
      ],
    );
  }
}
