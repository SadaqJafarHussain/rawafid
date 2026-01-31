import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class DetailsSliderScreen extends StatefulWidget {
  final List images;
  const DetailsSliderScreen({required this.images, super.key});

  @override
  State<DetailsSliderScreen> createState() => _DetailsSliderScreenState();
}

class _DetailsSliderScreenState extends State<DetailsSliderScreen> {
  final CarouselSliderController _controller = CarouselSliderController();
  int _current = 1;
  List<Widget>? imageSliders;
  final int maxIndicators = 5; // Maximum number of dots to show

  @override
  void initState() {
    super.initState();

    imageSliders = widget.images
        .map((item) {
      final imageUrl = item!=null
          ? 'https://rawafed.org/api/files/News/$item'
          : 'assets/images/place.jpg';

      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.fill,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }
                return  Container(
                  color: Colors.grey,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF0e1f4d),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Image.asset('assets/images/place.jpg', fit: BoxFit.fill);
              },
            ),
          ],
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    int indicatorCount = widget.images.length <= maxIndicators
        ? widget.images.length
        : maxIndicators;
    int pageIndex = _current % maxIndicators;

    return SizedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CarouselSlider(
            items: imageSliders,
            carouselController: _controller,
            options: CarouselOptions(
              autoPlayAnimationDuration: const Duration(seconds: 2),
              viewportFraction: 0.8,
              height: 200,
              autoPlay: true,
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                setState(() {
                  _current = index;
                });
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(indicatorCount, (index) {
              return GestureDetector(
                onTap: () => _controller.animateToPage(index),
                child: Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFCEE9D2)
                        : const Color(0xFF07112C))
                        .withOpacity(pageIndex == index ? 0.9 : 0.4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
