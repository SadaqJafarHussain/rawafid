import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:sizer/sizer.dart';

class ModernBottomNav extends StatelessWidget {
  const ModernBottomNav({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.cardBackground,
            AppTheme.primaryNavy,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryGold.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        child: BottomNavigationBar(
          currentIndex: Provider.of<AppProvider>(context).screenIndex,
          onTap: (index) {
            Provider.of<AppProvider>(context, listen: false)
                .changeScreenIndex(index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: [
            _buildBottomNavItem(
              Icons.home_rounded,
              "الرئيسية",
              0,
              Provider.of<AppProvider>(context).screenIndex,
            ),
            _buildBottomNavItem(
              Icons.menu_book_rounded,
              "مركز الدراسات",
              1,
              Provider.of<AppProvider>(context).screenIndex,
            ),
            _buildBottomNavItem(
              Icons.school_rounded,
              "دورات",
              2,
              Provider.of<AppProvider>(context).screenIndex,
            ),
            _buildBottomNavItem(
              Icons.people_rounded,
              "من نحن",
              3,
              Provider.of<AppProvider>(context).screenIndex,
            ),
          ],
          unselectedFontSize: 11.sp,
          selectedFontSize: 12.sp,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.bold,
          ),
          selectedItemColor: AppTheme.primaryGold,
          unselectedItemColor: AppTheme.textGray,
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(
    IconData icon,
    String label,
    int index,
    int currentIndex,
  ) {
    bool isSelected = index == currentIndex;
    return BottomNavigationBarItem(
      icon: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? AppTheme.goldGradient
              : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryGold.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : AppTheme.textGray,
        ),
      ),
      label: label,
    );
  }
}
