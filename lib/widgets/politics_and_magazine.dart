import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../screens/news_and_activities_screen.dart';
class ImageCarousel extends StatefulWidget {
  final List data;
  final String title;
  ImageCarousel({required this.title,required this.data});
  @override
  _ImageCarouselState createState() => _ImageCarouselState();
}
class _ImageCarouselState extends State<ImageCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Sample data for images, titles, and subtitles
  final List<String> images = [
    'assets/images/place.jpg',
    'assets/images/place.jpg',
    'assets/images/place.jpg',
  ];
  final List<String> titles = [
    "............",
    "............",
    "............",
  ];
  final List<String> subtitles = [
    "-------------------------",
    "-------------------------",
    "-------------------------",
  ];

  List? newsContent;
  List? newsTitles;
  List? networkImages;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.data.isNotEmpty){
      newsTitles=widget.data.map((item)=>item["title"]).toList();
      newsContent=widget.data.map((item)=>item["newsContent"]).toList();
      networkImages=widget.data.map((item)=>item["backgroundImageUrl"][0]).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10)
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Row for Image Count and Total
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_)=>NewsActivitiesScreen(news:widget.data,title:widget.title,)));
                      },
                      child:  Text("رؤية المزيد",
                          style: TextStyle(color: Color(0xFF0e1f4d),
                          fontSize: 14.sp)),
                    ),
                    Text(
                     widget.data.isEmpty? '${_currentIndex + 1} - ${images.length}':'${_currentIndex + 1} - ${networkImages!.length}', // Current Image and Total
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),

                   Text(
                      widget.title,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
        Divider(),
         const SizedBox(height: 10),

            // Title and Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    textDirection: TextDirection.rtl,
                   widget.data.isEmpty? titles[_currentIndex]:newsTitles![_currentIndex],
                    style:const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                   widget.data.isEmpty? subtitles[_currentIndex]:newsContent![_currentIndex],
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Image Carousel with PageView
            SizedBox(
              height: 200, // Adjust height as needed
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.data.isEmpty?images.length:networkImages!.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: widget.data.isEmpty?Image.asset(
                           images[index],
                            fit: BoxFit.contain,
                          ):Image.network("https://rawafed.org/api/files/News/${networkImages![index]}",
                            fit: BoxFit.contain,),
                        ),
                      );
                    },
                  ),

                  // Left Arrow
                  Positioned(
                    left: 10,
                    top: 0,
                    bottom: 0,
                    child: IconButton(
                      icon: CircleAvatar(
                        backgroundColor: Colors.grey.withOpacity(0.5),
                          child:const Center(child: Icon(Icons.arrow_forward_ios, color: Colors.white,))),
                      onPressed: () {
                        if (_currentIndex > 0) {
                          _pageController.previousPage(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeIn);
                        }
                      },
                    ),
                  ),

                  // Right Arrow
                  Positioned(
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: IconButton(
                      icon: CircleAvatar(
                          backgroundColor: Colors.grey.withOpacity(0.5),
                          child: Icon(Icons.arrow_back_ios, color: Colors.white)),
                      onPressed: () {
                      if(widget.data.isEmpty){
                        if (_currentIndex < images.length - 1) {
                          _pageController.nextPage(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeIn);
                        }
                      }else{
                        if (_currentIndex < networkImages!.length - 1) {
                          _pageController.nextPage(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeIn);
                        }
                      }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}