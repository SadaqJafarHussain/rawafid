import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/screens/goals_screen.dart';
import 'package:rawafid/screens/news_and_activities_screen.dart';
import 'package:rawafid/screens/articles_screen.dart';
import 'package:sizer/sizer.dart';
import '../providers/app_provider.dart';
import '../screens/contact_us_screen.dart';
import '../screens/web_view_screen.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryNavy,
              AppTheme.backgroundDark,
              AppTheme.cardBackground,
            ],
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              // Enhanced drawer header
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryNavy,
                      AppTheme.cardBackground,
                      AppTheme.secondaryNavy,
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.primaryGold.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -30,
                      right: -30,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryGold.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -40,
                      left: -40,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryGold.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    // Logo with animation
                    Center(
                      child: AnimatedBuilder(
                        animation: _fadeAnimation,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _fadeAnimation.value,
                            child: Container(
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryGold.withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                "assets/images/rwafid.png",
                                height: 80,
                                width: 80,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
            _buildDrawerItem(
              context,
              icon: Icons.home_rounded,
              title: 'الرئيسية',
              onTap: () {
                Provider.of<AppProvider>(context, listen: false).changeScreenIndex(0);
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.menu_book_rounded,
              title: 'مركز الدراسات',
              onTap: () {
                Provider.of<AppProvider>(context, listen: false).changeScreenIndex(1);
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.school_rounded,
              title: 'الدورات',
              onTap: () {
                Provider.of<AppProvider>(context, listen: false).changeScreenIndex(2);
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.newspaper_rounded,
              title: 'اخر الاخبار',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewsActivitiesScreen(
                      title: 'اخر الاخبار',
                      fetchData: (provider) => provider.getAllNews(),
                    ),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.local_activity_rounded,
              title: 'النشاطات',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewsActivitiesScreen(
                      title: 'النشاطات',
                      fetchData: (provider) => provider.getActivities(),
                    ),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.article_outlined,
              title: 'المقالات والدراسات',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ArticlesScreen()),
                );
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.stars_rounded,
              title: 'اهداف المنظمة',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GoalsScreen()),
                );
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.article_rounded,
              title: 'وكالة روافد نيوز',
              isHighlighted: true,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WebViewPage(
                      url: 'https://rawafednews.org/',
                    ),
                  ),
                );
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.groups_rounded,
              title: 'من نحن',
              onTap: () {
                Provider.of<AppProvider>(context, listen: false).changeScreenIndex(3);
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              context,
              icon: Icons.phone_callback_rounded,
              title: 'تواصل معنا',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ContactUsScreen()),
                );
              },
            ),
            SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isHighlighted
            ? LinearGradient(
                colors: [
                  AppTheme.primaryGold.withValues(alpha: 0.2),
                  AppTheme.lightGold.withValues(alpha: 0.2),
                ],
              )
            : null,
        border: isHighlighted
            ? Border.all(
                color: AppTheme.primaryGold.withValues(alpha: 0.3),
                width: 1,
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: isHighlighted
                        ? AppTheme.goldGradient
                        : LinearGradient(
                            colors: [
                              AppTheme.cardBackground,
                              AppTheme.secondaryNavy,
                            ],
                          ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (isHighlighted ? AppTheme.primaryGold : AppTheme.primaryGold)
                            .withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                      color: isHighlighted ? AppTheme.primaryGold : AppTheme.textLight,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isHighlighted ? AppTheme.primaryGold : AppTheme.textGray,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
