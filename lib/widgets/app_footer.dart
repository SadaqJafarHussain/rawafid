import 'package:flutter/material.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({Key? key}) : super(key: key);

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      print('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryNavy,
            AppTheme.secondaryNavy,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // Gold accent line at top
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                // Logo section
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset(
                    'assets/images/rwafid.png',
                    height: 100,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.image_not_supported,
                        size: 100,
                        color: AppTheme.textGray,
                      );
                    },
                  ),
                ),
                SizedBox(height: 24),

                // Copyright text
                Text(
                  'جميع الحقوق محفوظة © 2024',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryGold,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'منظمة روافد الأفنان للثقافة والتنمية المستدامة',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textLight,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 24),

                // Divider
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.primaryGold.withValues(alpha: 0.3),
                ),

                SizedBox(height: 24),

                // Social media section
                Text(
                  'تواصل معنا',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGold,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 16),

                // Social icons
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildSocialButton(Icons.send, 'Telegram', 'https://t.me/rawafedorg'),
                    _buildSocialButton(Icons.play_arrow, 'YouTube', 'https://youtube.com/@rawafedorg'),
                    _buildSocialButton(Icons.tag, 'X', 'https://x.com/rawafedorg'),
                    _buildSocialButton(Icons.music_note, 'TikTok', 'https://tiktok.com/@rawafedorg'),
                    _buildSocialButton(Icons.facebook, 'Facebook', 'https://facebook.com/rawafedorg'),
                    _buildSocialButton(Icons.camera_alt, 'Instagram', 'https://instagram.com/rawafedorg'),
                  ],
                ),

                SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(IconData icon, String label, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryGold.withValues(alpha: 0.2),
              AppTheme.primaryGold.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryGold.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: AppTheme.primaryGold,
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.textLight,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
