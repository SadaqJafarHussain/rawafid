import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/widgets/details_screen_slider.dart';
import 'package:rawafid/widgets/media_player_widget.dart';
import 'package:rawafid/widgets/mixed_media_carousel.dart';
import 'package:sizer/sizer.dart';

class NewsDetailsScreen extends StatefulWidget {
  final Map data; // News content

  NewsDetailsScreen({
    required this.data,
  });

  @override
  State<NewsDetailsScreen> createState() => _NewsDetailsScreenState();
}

class _NewsDetailsScreenState extends State<NewsDetailsScreen> {
  Map? fullDetails;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFullDetails();
  }

  Future<void> _fetchFullDetails() async {
    try {
      final id = widget.data["id"];
      if (id != null) {
        print("NewsDetailsScreen: Fetching full details for ID: $id");
        final provider = Provider.of<AppProvider>(context, listen: false);
        final response = await provider.getNewsById(id);

        if (response != null && response['success'] == true) {
          setState(() {
            fullDetails = response['details'];
            isLoading = false;
          });
          print("NewsDetailsScreen: Full details loaded successfully");
          print("NewsDetailsScreen: backgroundImageUrl = ${fullDetails!["backgroundImageUrl"]}");
        } else {
          // If API fails, use the passed data
          setState(() {
            fullDetails = widget.data;
            isLoading = false;
          });
        }
      } else {
        // No ID, use passed data
        setState(() {
          fullDetails = widget.data;
          isLoading = false;
        });
      }
    } catch (e) {
      print("NewsDetailsScreen: Error fetching full details: $e");
      // Fallback to passed data
      setState(() {
        fullDetails = widget.data;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayData = fullDetails ?? widget.data;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryNavy,
        title: Text(
          textDirection: TextDirection.rtl,
          displayData['title'] ?? '', // News Details in Arabic
          style: TextStyle(
            color: AppTheme.textLight,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryNavy,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Image Carousel or Single Image
                  _buildImageCarousel(displayData),
                  SizedBox(height: 16),
                  // Title Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: EdgeInsets.all(20),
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
                      child: Text(
                        displayData["title"] ?? '',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                          fontFamily: 'Cairo',
                        ),
                        textAlign: TextAlign.right, // Align for Arabic
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  // Content Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryNavy.withOpacity(0.08),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        textDirection: TextDirection.rtl,
                        displayData["newsContent"] ?? '',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppTheme.textLight,
                          fontFamily: 'Cairo',
                          height: 1.8, // Line height for better readability
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  // Media Player - Displays images and videos in a unified swipeable carousel
  Widget _buildImageCarousel(Map data) {
    print("NewsDetailsScreen: backgroundImageUrl = ${data["backgroundImageUrl"]}");
    print("NewsDetailsScreen: imageUrl = ${data["imageUrl"]}");

    // Generate hero tag based on item ID or first image URL
    // Use unique prefix to avoid conflicts with home screen Hero widgets
    final heroTag = 'details_activity_${data["id"] ?? data["backgroundImageUrl"]?[0] ?? ""}';

    // Check if we have backgroundImageUrl (can be String or List)
    final backgroundMedia = data["backgroundImageUrl"];

    // Handle String (single video)
    if (backgroundMedia is String && backgroundMedia.isNotEmpty) {
      print("NewsDetailsScreen: Using single video/image: $backgroundMedia");
      return MixedMediaCarousel(
        mediaUrls: [backgroundMedia],
        baseUrl: 'https://rawafed.org/api/files/News',
        heroTag: heroTag,
      );
    }

    // Handle List (multiple images/videos)
    if (backgroundMedia is List && backgroundMedia.isNotEmpty) {
      // Convert to List<String>
      List<String> mediaUrls = [];
      for (var media in backgroundMedia) {
        if (media is String) {
          mediaUrls.add(media);
        }
      }

      if (mediaUrls.isNotEmpty) {
        print("NewsDetailsScreen: Using mixed media carousel with ${mediaUrls.length} items");
        return MixedMediaCarousel(
          mediaUrls: mediaUrls,
          baseUrl: 'https://rawafed.org/api/files/News',
          heroTag: heroTag,
        );
      }
    }

    // Fallback to imageUrl if backgroundImageUrl is empty
    if (data["imageUrl"] != null && data["imageUrl"] != "") {
      print("NewsDetailsScreen: Using imageUrl fallback");
      return MixedMediaCarousel(
        mediaUrls: [data["imageUrl"]],
        baseUrl: 'https://rawafed.org/api/files/News',
        heroTag: heroTag,
      );
    }

    // No media at all, show placeholder
    print("NewsDetailsScreen: No media found, showing placeholder");
    return Container(
      height: 250,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Image.asset('assets/images/place.jpg', fit: BoxFit.cover),
      ),
    );
  }
}
