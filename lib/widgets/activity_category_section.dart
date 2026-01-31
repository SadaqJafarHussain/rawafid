import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/news_and_activities_screen.dart';
import 'package:rawafid/screens/news_details_screen.dart';
import 'package:sizer/sizer.dart';

class ActivityCategorySection extends StatelessWidget {
  final String title;
  final List<Map> activities;
  final IconData icon;

  const ActivityCategorySection({
    Key? key,
    required this.title,
    required this.activities,
    required this.icon,
  }) : super(key: key);

  // Check if an item has video by file extension
  // Handles both String (single video) and List (multiple images/videos)
  bool _hasVideo(dynamic mediaUrls) {
    if (mediaUrls == null) return false;

    // If it's a String (single video file)
    if (mediaUrls is String) {
      final lower = mediaUrls.toLowerCase();
      return lower.endsWith('.mp4') ||
          lower.endsWith('.mov') ||
          lower.endsWith('.avi') ||
          lower.endsWith('.webm') ||
          lower.endsWith('.m4v') ||
          lower.endsWith('.mkv');
    }

    // If it's a List (multiple files)
    if (mediaUrls is List) {
      if (mediaUrls.isEmpty) return false;

      for (var url in mediaUrls) {
        if (url is String) {
          final lower = url.toLowerCase();
          if (lower.endsWith('.mp4') ||
              lower.endsWith('.mov') ||
              lower.endsWith('.avi') ||
              lower.endsWith('.webm') ||
              lower.endsWith('.m4v') ||
              lower.endsWith('.mkv')) {
            return true;
          }
        }
      }
    }

    return false;
  }

  // Fetch full details to check for videos
  Future<bool> _checkItemHasVideo(BuildContext context, String id) async {
    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final details = await provider.getNewsById(id);

      if (details != null && details['success'] == true) {
        final detailsData = details['details'];
        final bgUrls = detailsData['backgroundImageUrl'];
        return _hasVideo(bgUrls);
      }
    } catch (e) {
      print('Error checking video: $e');
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Filter activities with valid images
    final validActivities = activities.where((item) {
      final bgImages = item["backgroundImageUrl"];
      return bgImages != null && bgImages is List && bgImages.isNotEmpty;
    }).toList();

    if (validActivities.isEmpty) {
      return SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Modern Section Header
          Padding(
            padding: EdgeInsets.only(bottom: 16, right: 8, left: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // View All Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsActivitiesScreen(
                            news: validActivities,
                            title: title,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color(0xFFc5a25f).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Color(0xFFc5a25f),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'عرض الكل',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_back_rounded,
                            color: Color(0xFFc5a25f),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Title and Icon
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF0e1f4d),
                              Color(0xFF2e38bd),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF0e1f4d).withOpacity(0.15),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Activities Grid
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: validActivities.length > 4 ? 4 : validActivities.length,
              itemBuilder: (context, index) {
                final activity = validActivities[index];
                final bgImages = activity["backgroundImageUrl"] as List;
                final imageUrl = bgImages.isNotEmpty
                    ? 'https://rawafed.org/api/files/News/${bgImages[0]}'
                    : '';
                final itemId = activity["id"] ?? '';

                return FutureBuilder<bool>(
                  future: _checkItemHasVideo(context, itemId),
                  builder: (context, snapshot) {
                    final hasVideo = snapshot.data ?? false;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NewsDetailsScreen(data: activity),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF0e1f4d).withOpacity(0.08),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Background Image with Hero animation
                                Hero(
                                  tag: 'grid_activity_${itemId}',
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/place.jpg',
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                                ),
                                // Gradient Overlay
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.8),
                                      ],
                                      begin: Alignment.center,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                                // Video Badge - only show if has video
                                if (hasVideo)
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade600,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.15),
                                            blurRadius: 4,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.play_circle_rounded,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'فيديو',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                // Title
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(16),
                                    child: Text(
                                      activity["title"] ?? '',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        height: 1.3,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.5),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
