import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LatestNewsShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[400]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row of circles with small rectangles below each
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(3, (index) {
                return Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration:const BoxDecoration(
                        color: Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 30,
                      height: 8,
                      color: Colors.grey,
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 16),

            // Top row with text and small rectangle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 100,
                  height: 16,
                  color: Colors.grey,
                ),
                Container(
                  width: 60,
                  height: 16,
                  color: Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Long rectangle for title
            Container(
              width: double.infinity,
              height: 16,
              color: Colors.grey,
            ),
            const SizedBox(height: 8),

            // Three lines of content placeholder
            Container(
              width: double.infinity,
              height: 8,
              color: Colors.grey,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              height: 8,
              color: Colors.grey,
            ),
            const SizedBox(height: 8),
            Container(
              width: 200,
              height: 8,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),

            // Date and Time button placeholder
            Container(
              width: 120,
              height: 30,
              color: Colors.grey,
              alignment: Alignment.center,
              child: Text(
                "Date and Time",
                style: TextStyle(color: Colors.black),
              ),
            ),
            const SizedBox(height: 16),

            // Show More button placeholder
            Container(
              width: 120,
              height: 30,
              color: Colors.grey,
              alignment: Alignment.center,
              child: Text(
                "show more",
                style: TextStyle(color: Colors.black),
              ),
            ),

            const SizedBox(height: 16),

            // Placeholder for a large rectangle, like an image or content block
            Container(
              width: double.infinity,
              height: 100,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: Scaffold(
      appBar: AppBar(
        title: Text("Shimmer Effect Example"),
      ),
      body: LatestNewsShimmer(),
    ),
  ));
}
