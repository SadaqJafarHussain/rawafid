import 'package:flutter/material.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:sizer/sizer.dart';

class GoalsScreen extends StatefulWidget {
  @override
  _GoalsScreenState createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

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
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '- ',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGold,
            ),
          ),
          Expanded(
            child: Text(
              point.trim() + '.', // Trim spaces and add period back for readability
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textGray,
                fontFamily: 'Cairo',
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    )).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(
          "منظمة روافد",
          style: TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            fontFamily: 'Cairo',
          ),
        ),
        backgroundColor: AppTheme.primaryNavy,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
      ),
      backgroundColor: AppTheme.backgroundDark,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        Container(
                          height: 30.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppTheme.cardBackground,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryNavy.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                images[index],
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titles[index],
                                style:  TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryNavy,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._buildDescriptionWidgets(descriptions[index]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 1.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                      (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    width: _currentIndex == index ? 10 : 8,
                    height: _currentIndex == index ? 10 : 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index ? AppTheme.primaryNavy : AppTheme.textGray,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
