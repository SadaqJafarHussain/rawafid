import 'package:flutter/material.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/widgets/details_screen_slider.dart';
import 'package:sizer/sizer.dart';

class ResearchDetailScreen extends StatelessWidget {
  final Map data; // Research content

  const ResearchDetailScreen({
    Key? key,
    required this.data,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryNavy,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
        title: Text(
          textDirection: TextDirection.rtl,
          data['title'] ?? 'تفاصيل البحث',
          style: TextStyle(
            color: AppTheme.textLight,
            fontSize: 16.sp,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Image Carousel or Single Image
            if (data['backgroundImageUrl'] != null)
              _buildImageCarousel(),
            SizedBox(height: 16),

            // Title Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                data["title"] ?? 'عنوان البحث',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGold,
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.right, // Align for Arabic
              ),
            ),
            SizedBox(height: 8),

            // Author Name (if available)
            if (data['name'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      data['name'],
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.textLight.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.person_outline,
                      size: 18,
                      color: AppTheme.primaryGold,
                    ),
                  ],
                ),
              ),
            SizedBox(height: 8),

            // Research Category/Type (if available)
            if (data['category'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data['category'],
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.primaryGold,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
            SizedBox(height: 16),

            // Abstract/Summary Section
            if (data['abstract'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الملخص',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      textDirection: TextDirection.rtl,
                      data['abstract'],
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: AppTheme.textLight,
                        height: 1.8,
                        fontFamily: 'Cairo',
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            SizedBox(height: 16),

            // Description/Content Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                textDirection: TextDirection.rtl,
                data["description"] ?? data["content"] ?? 'لا يوجد وصف متاح',
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppTheme.textLight,
                  height: 1.8, // Line height for better readability
                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.justify,
              ),
            ),
            SizedBox(height: 24),

            // Download/View PDF Button (if PDF URL is available)
            if (data['pdfUrl'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Open PDF viewer or download
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('سيتم فتح البحث قريباً'),
                          backgroundColor: Color(0xff0e1f4d),
                        ),
                      );
                    },
                    icon: Icon(Icons.description),
                    label: Text(
                      'عرض البحث',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff0e1f4d),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Image Carousel or Single Image
  Widget _buildImageCarousel() {
    return Container(
      height: 250,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: DetailsSliderScreen(images: data["backgroundImageUrl"]!),
      ),
    );
  }
}
