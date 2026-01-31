import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CenterStudyNewsShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image section
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[500],
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.0),
                      bottomLeft: Radius.circular(16.0),
                    ),
                  ),
                ),
                // Text section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Title
                        Container(
                          width: 180,
                          color: Colors.grey[500],
                        ),
                        SizedBox(height: 8),
                        // Subtitle
                        Container(
                          height: 16,
                          width: 180,
                          color: Colors.grey[500],
                        ),
                        SizedBox(height: 8),
                        Container(
                          height: 14,
                          width: 220,
                          color: Colors.grey[500],
                        ),
                        SizedBox(height: 8),
                        Container(
                          height: 14,
                          width: 250,
                          color: Colors.grey[500],
                        ),
                        SizedBox(height: 16),
                        // Button
                        Container(
                          height: 16,
                          width: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
