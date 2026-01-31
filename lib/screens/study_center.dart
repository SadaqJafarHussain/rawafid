import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/screens/goals_screen.dart';
import 'package:rawafid/widgets/activities_slider.dart';
import 'package:rawafid/widgets/activity_category_section.dart';
import 'package:rawafid/widgets/app_footer.dart';
import 'package:rawafid/widgets/center_study_news_shimmer.dart';
import 'package:rawafid/widgets/drawer_widget.dart';
import 'package:rawafid/widgets/modern_app_bar.dart';
import 'package:rawafid/widgets/modern_bottom_nav.dart';
import 'package:rawafid/widgets/politics_and_magazine.dart';
import 'package:rawafid/widgets/politics_shimmer.dart';
import 'package:rawafid/widgets/shimmer_activites.dart';
import 'package:rawafid/widgets/sudy_center_card.dart';
import 'package:sizer/sizer.dart';
import '../providers/app_provider.dart';
import '../widgets/center_study_news_card.dart';
import 'news_and_activities_screen.dart';

class StudyCenter extends StatefulWidget {
  const StudyCenter({super.key});

  @override
  State<StudyCenter> createState() => _StudyCenterState();
}

class _StudyCenterState extends State<StudyCenter> {
  Stream<List<Map>>? activities;

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      activities = Provider.of<AppProvider>(context, listen: false)
          .streamAllNews()
          .asBroadcastStream();
    });
    super.initState();
  }

 List<String> _images=[
   "assets/images/boss.png",
   "assets/images/goals.png",
   "assets/images/struc.jpg",
 ];
  List<String> _titles=[
    "رؤساء الأقسام",
    " اهداف",
    " هيكلية",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: AppTheme.backgroundDark,
      endDrawer:  DrawerWidget(),
      body: CustomScrollView(
        slivers: [
          // Unified Modern App Bar
          ModernAppBar(
            title: "مركز روافد للدراسات",
          ),

          // Scrollable Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                SizedBox(height: 8),
                  // Horizontal ListView for Cards
                  SizedBox(
                    height: 30.h,
                    child: ListView.builder(
                      itemCount: _images.length,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      itemBuilder: (context, index) {
                        return StudyCenterCard(
                          imagePath: _images[index],
                          text: _titles[index],
                          onPressed: () {
                            onPressedFunction(index);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<List<Map>>(
                      future: Provider.of<AppProvider>(context).getCenterActivities(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return ShimmerEffectActivities();
                        }

                        // Handle error state
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'حدث خطأ في تحميل النشاطات',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          );
                        }

                        // Handle empty or null data
                        if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'لا توجد نشاطات متاحة حالياً',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          );
                        }

                        // Filter activities to only include those with valid background images
                        final validActivities = snapshot.data!
                            .where((item) =>
                              item["backgroundImageUrl"] != null &&
                              item["backgroundImageUrl"] is List &&
                              (item["backgroundImageUrl"] as List).isNotEmpty)
                            .toList();

                        // If no valid activities found, show message
                        if (validActivities.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'لا توجد نشاطات متاحة حالياً',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          );
                        }

                        return Column(
                            children: [
                              Padding(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 18.0),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.push(context, MaterialPageRoute(builder: (_)=>NewsActivitiesScreen(news:validActivities,title: "نشاطات المركز",)));
                                        },
                                        child:  Text("رؤية المزيد",
                                            style: TextStyle(
                                            fontSize: 15.sp
                                            )),
                                      ),
                                    ),

                                    // Latest News Section
                                    Text(
                                      "نشاطات المركز",
                                      style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              // Banner Slider
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: ActivitiesSlider(slider: validActivities),
                              ),
                            ],
                          );
                      }),
                  const SizedBox(height: 20),

                  // News Card
                  FutureBuilder(
                      future: Provider.of<AppProvider>(context,listen: false).getAllNews(),
                      builder: (context,snapshot){
                        if(snapshot.connectionState==ConnectionState.waiting){
                          return CenterStudyNewsShimmer();
                        }

                        // Handle error state
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'حدث خطأ في تحميل الأخبار',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        }

                        // Handle empty or null data
                        if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'لا توجد أخبار متاحة حالياً',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          );
                        }

                        // Check if first item has valid background image
                        bool hasValidImage = snapshot.data!.first["backgroundImageUrl"] != null &&
                            snapshot.data!.first["backgroundImageUrl"] is List &&
                            (snapshot.data!.first["backgroundImageUrl"] as List).isNotEmpty;

                        if (!hasValidImage) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'لا توجد أخبار متاحة حالياً',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: [
                            CenterStudyNewsCard(
                              data: snapshot.data!.first,
                              imagePath: snapshot.data!.first["backgroundImageUrl"][0],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Container(
                                alignment: Alignment.center,
                                decoration:BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppTheme.primaryNavy,
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (_)=>NewsActivitiesScreen(news:snapshot.data!,title: "اخر الاخبار",)));
                                  },
                                  child: Text("كل الاخبار", style: TextStyle(color: Colors.white)),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                  const SizedBox(height: 20),


                  // Image Carousel - Politics
                  FutureBuilder<List<Map>>(
                    future: Provider.of<AppProvider>(context).getPolitics(),
                    builder: (context, snapshot) {
                      if(snapshot.connectionState == ConnectionState.waiting){
                        return PoliticsShimmer();
                      }

                      // Handle error state
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'حدث خطأ في تحميل ورقة السياسات',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }

                      // Handle empty or null data
                      if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                        return SizedBox.shrink(); // Hide section if no data
                      }

                      return ImageCarousel(data: snapshot.data!,title: 'ورقة السياسات',);
                    }
                  ),
                  // Image Carousel - Magazine
                  FutureBuilder<List<Map>>(
                      future: Provider.of<AppProvider>(context).getMagazine(),
                      builder: (context, snapshot) {
                        if(snapshot.connectionState == ConnectionState.waiting){
                          return PoliticsShimmer();
                        }

                        // Handle error state
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'حدث خطأ في تحميل المجلة',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        }

                        // Handle empty or null data
                        if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return SizedBox.shrink(); // Hide section if no data
                        }

                        return ImageCarousel(data: snapshot.data!,title: 'المجلة',);
                      }
                  ),

                  // Activity Category - Seminars (الندوات)
                  FutureBuilder<List<Map>>(
                      future: Provider.of<AppProvider>(context).getActivitiesByCategory('الندوات'),
                      builder: (context, snapshot) {
                        if(snapshot.connectionState == ConnectionState.waiting){
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(color: AppTheme.primaryNavy),
                            ),
                          );
                        }

                        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return SizedBox.shrink();
                        }

                        return ActivityCategorySection(
                          title: 'الندوات',
                          activities: snapshot.data!,
                          icon: Icons.people_alt_rounded,
                        );
                      }
                  ),

                  // Activity Category - Festivals (المهرجانات)
                  FutureBuilder<List<Map>>(
                      future: Provider.of<AppProvider>(context).getActivitiesByCategory('المهرجانات'),
                      builder: (context, snapshot) {
                        if(snapshot.connectionState == ConnectionState.waiting){
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(color: AppTheme.primaryNavy),
                            ),
                          );
                        }

                        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return SizedBox.shrink();
                        }

                        return ActivityCategorySection(
                          title: 'المهرجانات',
                          activities: snapshot.data!,
                          icon: Icons.celebration_rounded,
                        );
                      }
                  ),

                  // Activity Category - Meetings (اللقاءات)
                  FutureBuilder<List<Map>>(
                      future: Provider.of<AppProvider>(context).getActivitiesByCategory('اللقاءات'),
                      builder: (context, snapshot) {
                        if(snapshot.connectionState == ConnectionState.waiting){
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(color: AppTheme.primaryNavy),
                            ),
                          );
                        }

                        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                          return SizedBox.shrink();
                        }

                        return ActivityCategorySection(
                          title: 'اللقاءات',
                          activities: snapshot.data!,
                          icon: Icons.groups_rounded,
                        );
                      }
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

  onPressedFunction(int index){
    if(index==0){
      return;
    }else if(index==1){
      Navigator.push(context, MaterialPageRoute(builder: (_)=>GoalsScreen()));
    }else{
      return;
    }
  }
}
