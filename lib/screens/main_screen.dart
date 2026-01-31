import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/web_view_screen.dart';
import 'package:rawafid/widgets/latest_news_shimmer.dart';
import 'package:rawafid/widgets/shimmer_slider.dart';
import 'package:sizer/sizer.dart';

import '../widgets/about_us_section.dart';
import '../widgets/app_footer.dart';
import '../widgets/banner_slider.dart';
import '../widgets/build_icon_main.dart';
import '../widgets/build_news_card.dart';
import '../widgets/drawer_widget.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_bottom_nav.dart';
import 'news_and_activities_screen.dart';
import 'news_details_screen.dart';
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late List<AnimationController> _animationControllers;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;
  final List<GlobalKey> _cardKeys = List.generate(3, (index) => GlobalKey());
  final List<bool> _hasAnimated = [false, false, false];
  final ScrollController _scrollController = ScrollController();


  final List<String> images = [
    'assets/images/goal1.png',
    'assets/images/goal2.png',
    'assets/images/goal3.png',
  ];

  final List<String> titles = [
    "أهداف منظمة روافد",
    "مبدأ منظمة روافد",
    "رؤية منظمة روافد",
  ];

  final List<String> descriptions = [
    "تقويم المنظومة الأخلاقية والحفاظ على ديننا الإسلامي المحمدي الأصيل. تقوية الفرد والمجتمع وتمكين الشباب وتطوير قدراتهم المعرفية والعلمية. خلق جسر متصل بين الأجيال والسعي للاستفادة القصوى من التجارب السابقة لتجنب الأخطاء الماضية. تحصين المجتمع لاسيما الشباب من الأفكار الدخيلة وحمايته من الانحراف. غرس روح المبادرات التطوعية والتكافل الاجتماعي لدى المجتمع. الارتقاء بمستوى الوعي لدى الشباب",
    "الولاء للعراق. الإيمان بالقانون والدستور. الانفتاح الفكري وتقبل الرأي والرأي الآخر. رفع مستوى الوعي الثقافي لدى الشباب. الحفاظ على المنظومة الأخلاقية والقيمية للمجتمع",
    "السعي لتشريع قانون الأمن الثقافي والتصدي لحملات التشويه الفكرية ومشاريع تسميم وتخريب الفرد والمجتمع. فتح دورات تثقيفية وتعليمية لكافة شرائح المجتمع المدني العراقي. تدريب العاطلين عن العمل وتمكينهم من تأسيس مشاريعهم الخاصة. إقامة الندوات والمؤتمرات العلمية والثقافية لتطوير عملية التنمية والبناء لدى الشباب",
  ];

  List<Widget> _buildDescriptionWidgets(String text) {
    var points = text.split('.'); // Split the text by periods
    points.removeWhere((element) => element.isEmpty); // Remove any empty strings that might result from split
    return points.map((point) => Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppTheme.primaryGold,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              point.trim() + '.', // Trim spaces and add period back for readability
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textLight,
                fontFamily: 'Cairo',
                height: 1.5,
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    )).toList();
  }

  Widget _buildAnimatedGoalCard(int index) {
    return Container(
      key: _cardKeys[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: FadeTransition(
          opacity: _fadeAnimations[index],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryGold.withValues(alpha: 0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Image section
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.cardBackground,
                          AppTheme.secondaryNavy,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Image.asset(
                          images[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  // Simple gold divider
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                    ),
                  ),
                  // Content section
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with icon
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.emoji_events_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                titles[index],
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ..._buildDescriptionWidgets(descriptions[index]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  @override
  void initState() {
    super.initState();

    // Initialize animation controllers for each goal card
    _animationControllers = List.generate(
      3,
      (index) => AnimationController(
        duration: Duration(milliseconds: 700),
        vsync: this,
      ),
    );

    // Create slide animations from right to left
    _slideAnimations = _animationControllers.map((controller) {
      return Tween<Offset>(
        begin: Offset(0.5, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ));
    }).toList();

    // Create fade animations
    _fadeAnimations = _animationControllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeIn,
      ));
    }).toList();

    // Add scroll listener to check visibility
    _scrollController.addListener(_checkVisibility);

    // Initial check after a delay to allow build to complete
    Future.delayed(Duration(milliseconds: 500), () {
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    for (int i = 0; i < _cardKeys.length; i++) {
      if (_hasAnimated[i]) continue;

      final RenderBox? renderBox = _cardKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) continue;

      final position = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;
      final screenHeight = MediaQuery.of(context).size.height;

      // Check if card is visible on screen
      if (position.dy < screenHeight - 100 && position.dy + size.height > 0) {
        _hasAnimated[i] = true;
        // Stagger animations
        Future.delayed(Duration(milliseconds: i * 150), () {
          if (mounted) {
            _animationControllers[i].forward();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_checkVisibility);
    _scrollController.dispose();
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      endDrawer: DrawerWidget(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Unified Modern App Bar
          ModernAppBar(
            title: "منظمة روافد",
            showNotifications: true,
          ),

          // Scrollable Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 8),
              // Fetch news once and use for both banner and latest news
              FutureBuilder<List<Map<String, dynamic>>>(
                  future: Provider.of<AppProvider>(context, listen: false).getAllNews(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting || !snapshot.hasData) {
                      return Column(
                        children: [
                          ShimmerSlider(),
                          const SizedBox(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              "اقسام المنظمة",
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textLight,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: LatestNewsShimmer(),
                          ),
                        ],
                      );
                    } else {
                      // Get first 6 news articles for the banner slider
                      final bannerNews = snapshot.data!.take(6).toList();
                      return Column(
                      children: [
                        // Banner Slider
                        BannerSlider(
                          newsArticles: bannerNews,
                          onTap: (article) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NewsDetailsScreen(data: article),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Organization Sections Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            "اقسام المنظمة",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Modern Organization Cards
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              BuildIconMain(
                                imagePath: "assets/images/rwafid.png",
                                label: "منظمة روافد",
                                fun: (){
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => WebViewPage(
                                        url: 'https://rawafed.org',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              BuildIconMain(
                                imagePath: "assets/images/center.png",
                                label: "مركز روافد للدراسات والبحوث",
                                fun: (){
                                  Provider.of<AppProvider>(context,listen: false).changeScreenIndex(1);
                                },
                              ),
                              BuildIconMain(
                                imagePath: "assets/images/news.png",
                                label: "وكالة روافد نيوز",
                                fun: (){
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // About Us Section - من نحن
                        AboutUsSection(),
                        const SizedBox(height: 40),

                        // Latest News Section with enhanced gradient
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.cardBackground,
                                  AppTheme.secondaryNavy,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.primaryGold.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // View More Button with gradient
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => NewsActivitiesScreen(
                                            news: snapshot.data!,
                                            title: "اخر الاخبار",
                                          ),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.goldGradient,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.primaryGold.withValues(alpha: 0.4),
                                            blurRadius: 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'عرض الكل',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_back_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Title with enhanced icon
                                Row(
                                  children: [
                                    Text(
                                      "اخر الاخبار",
                                      style: TextStyle(
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textLight,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Container(
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.goldGradient,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.primaryGold.withValues(alpha: 0.4),
                                            blurRadius: 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.article_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap:(){
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NewsDetailsScreen(data:snapshot.data!.first),
                              ),
                            );
                          },
                          child: NewsCard(
                            data: snapshot.data!.first,
                            imagePath: snapshot.data!.first["backgroundImageUrl"][0],
                            isMain: true,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    );
                  }
                }),
              // Youth Development Section - Title with gold dividers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.primaryGold,
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'تطوير الشباب',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textLight,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryGold,
                              Colors.transparent,
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Youth Development Image from website
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: Image.asset(
                  "assets/images/gols.png",
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 40),
              // Goals Title Section - أهدافنا
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.primaryGold,
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'أهدافنا',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryGold,
                              Colors.transparent,
                            ],
                            stops: [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Goals displayed in column with animations
              Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: List.generate(
                    images.length,
                    (index) => _buildAnimatedGoalCard(index),
                  ),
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
}
