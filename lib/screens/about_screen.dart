import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/screens/web_view_screen.dart';
import 'package:rawafid/widgets/app_footer.dart';
import 'package:rawafid/widgets/drawer_widget.dart';
import 'package:rawafid/widgets/modern_app_bar.dart';
import 'package:rawafid/widgets/modern_bottom_nav.dart';
import 'package:sizer/sizer.dart';

import '../providers/app_provider.dart';

class AboutScreen extends StatefulWidget {
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark, 
      endDrawer: DrawerWidget(),
      body: CustomScrollView(
        slivers: [
          // Unified Modern App Bar
          ModernAppBar(
            title: "من نحن",
          ),

          // Scrollable Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 16),

                // Hero Image
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    height: 30.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryNavy.withOpacity(0.12),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/aboutus.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // About Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryNavy.withOpacity(0.08),
                          blurRadius: 20,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'منظمة روافد',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primaryNavy,
                                    AppTheme.secondaryNavy,
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryNavy.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.info_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          textDirection: TextDirection.rtl,
                          'نحن تجمع شبابي يهدف الى تثـقيف الشــباب اجتماعيـاً و سياسياً و تأهيلهم للأمام بجوانب الحياة العامة لخلـــق جيل من الشباب قادر على قيادة العراق في المستقبـــل و من اولويات التجمع الاهتمام بالمواهب الشابة و يتمثل بإقامة دورات تطوعية و ورش للعمل و المؤتمرات التـــي تسعى لتحقيق طموحات الشاب العراقي و ايصـال هــذه الفئة الى افضل النجاحات',
                          style: TextStyle(
                            fontSize: 14.sp,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Departments Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'اقسام المنظمة',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryNavy,
                                  AppTheme.secondaryNavy,
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryNavy.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.business_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.start,
                          children: [
                            _buildDepartmentChip('ادارة'),
                            _buildDepartmentChip('العلاقات والاعلام'),
                            _buildDepartmentChip('ممثلين المحافظات'),
                            _buildDepartmentChip('المكتب القانوني'),
                            InkWell(
                              onTap: (){
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => WebViewPage(
                                      url: 'https://rawafednews.org/',
                                    ),
                                  ),
                                );
                              },
                              child: _buildDepartmentChip('وكالة روافد نيوز', isHighlighted: true),
                            ),
                            InkWell(
                              onTap: (){
                                Provider.of<AppProvider>(context, listen: false)
                                    .changeScreenIndex(1);
                              },
                              child: _buildDepartmentChip('مركز روافد للدراسات والبحوث', isHighlighted: true),
                            ),
                            _buildDepartmentChip('رابطة طلابية (bridge)'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
                // Footer
                AppFooter(),
              ],
            ),
          ),
        ],
      ),

      // Unified Modern Bottom Navigation
      bottomNavigationBar: ModernBottomNav(),
    );
  }

  Widget _buildDepartmentChip(String title, {bool isHighlighted = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
      decoration: BoxDecoration(
        gradient: isHighlighted
          ? LinearGradient(
              colors: [
                AppTheme.primaryNavy,
                AppTheme.secondaryNavy,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : LinearGradient(
              colors: [
                Colors.white,
                Color(0xFFF5F7FA),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        border: Border.all(
          color: isHighlighted ? Colors.transparent : AppTheme.primaryNavy.withOpacity(0.2),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
              ? AppTheme.primaryNavy.withOpacity(0.4)
              : Colors.black.withOpacity(0.05),
            blurRadius: isHighlighted ? 12 : 6,
            offset: Offset(0, isHighlighted ? 4 : 2),
          ),
        ],
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
          color: isHighlighted ? Colors.white : AppTheme.primaryNavy,
        ),
      ),
    );
  }
}
