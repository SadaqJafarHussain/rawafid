import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:rawafid/screens/about_screen.dart';
import 'package:rawafid/screens/course_application_form.dart';
import 'package:rawafid/screens/main_screen.dart';
import 'package:http/http.dart' as http;
import 'package:rawafid/screens/study_center.dart';

class AppProvider with ChangeNotifier{
 final String baseUrl = "https://rawafed.org";
 final String sliderImageBaseUrl="https://rawafed.org/api/files/sliderImage/";

  // FCM Token Management
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Store FCM token in the provider
  void setFcmToken(String? token) {
    _fcmToken = token;
    notifyListeners();
  }

  /// Send FCM token to backend API
  /// The backend endpoint can be configured here
  Future<void> sendFcmTokenToServer(String token) async {
    final url = Uri.parse('$baseUrl/api/fcm/register');

    try {
      // Get device information
      String deviceModel = 'Unknown';
      String osVersion = 'Unknown';

      if (Platform.isAndroid) {
        deviceModel = 'Android Device';
        osVersion = 'Android';
      } else if (Platform.isIOS) {
        deviceModel = 'iOS Device';
        osVersion = 'iOS';
      }

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': token,
          'deviceType': Platform.isAndroid ? 'android' : 'ios',
          'deviceInfo': {
            'model': deviceModel,
            'osVersion': osVersion,
            'appVersion': '1.0.6',
          }
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('FCM token sent successfully to backend');
        print('Response: ${response.body}');
      } else {
        print('Failed to send FCM token: ${response.statusCode}');
        print('Error: ${response.body}');
      }
    } catch (e) {
      print('Error sending FCM token to backend: $e');
    }
  }

  /// Subscribe device to notification topics
  Future<void> subscribeToTopics(String token, List<String> topics) async {
    final url = Uri.parse('$baseUrl/api/fcm/subscribe');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': token,
          'topics': topics,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Successfully subscribed to topics: $topics');
        print('Response: ${response.body}');
      } else {
        print('Failed to subscribe to topics: ${response.statusCode}');
        print('Error: ${response.body}');
      }
    } catch (e) {
      print('Error subscribing to topics: $e');
    }
  }

  /// Unregister device token from backend
  Future<void> unregisterToken(String token) async {
    final url = Uri.parse('$baseUrl/api/fcm/unregister');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'token': token,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('FCM token unregistered successfully');
        print('Response: ${response.body}');
      } else {
        print('Failed to unregister FCM token: ${response.statusCode}');
        print('Error: ${response.body}');
      }
    } catch (e) {
      print('Error unregistering FCM token: $e');
    }
  }

  int _screenIndex=0;
  get screenIndex=>_screenIndex;
  List<Widget> _screens=[
    MainScreen(),
    StudyCenter(),
    CourseApplicationForm(),
    AboutScreen(),
  ];
  get screens=>_screens;
  changeScreenIndex(int index){
    _screenIndex=index;
    notifyListeners();
  }
// GET: Get All News - Fetches all news from /api/news/all endpoint
  Future<List<Map<String, dynamic>>> getAllNews() async {
    try {
      final url = Uri.parse("$baseUrl/api/news/all");
      print("Fetching all news from /api/news/all");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = json.decode(response.body);

        if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
          List<Map<String, dynamic>> allNews = List<Map<String, dynamic>>.from(data['details']['docs']);

          int totalPages = data['details']['pages'] ?? 0;
          int totalDocs = data['details']['total'] ?? 0;
          print("getAllNews: Success! Fetched ${allNews.length} news items (Total: $totalDocs, Pages: $totalPages)");

          return allNews;
        } else {
          throw Exception('Unexpected JSON structure or missing data');
        }
      } else {
        throw Exception('Failed to load news, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getAllNews: $e");
      throw Exception("Error in getAllNews: $e");
    }
  }


  // Stream: Continuously fetch all news
  Stream<List<Map<String, dynamic>>> streamAllNews() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 1));

      try {
        var news = await getAllNews();
        yield news;
      } catch (e) {
        print("Error in streamAllNews: $e");
        yield []; // Yield empty list on error
      }
    }
  }

  // GET: Get Data
  Future<Map> getData({int page = 1, int paginate = 4}) async {
    final url =
    Uri.parse("$baseUrl/api/news/data?&page=$page&search=&paginate=$paginate");
    final response = await http.get(url);
var data=json.decode(response.body);
    if (data["success"]==true) {
      print("this is the data which i don't know : ::::: ${response.body}");
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  // GET: Get News by ID
  Future<dynamic> getNewsById(String id) async {
    final url = Uri.parse("$baseUrl/api/news/getNews?id=$id");
    try {
      print("Fetching news by ID: $id");
      print("URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      print("getNewsById response status: ${response.statusCode}");
      print("getNewsById response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        print("getNewsById decoded data: $data");
        return data;
      } else {
        throw Exception('Failed to load news, status code: ${response.statusCode}, body: ${response.body}');
      }
    } catch (e) {
      print("Error in getNewsById: $e");
      throw Exception("Error in getNewsById: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getSliderImages() async {
    final url = Uri.parse("$baseUrl/api/sliderImage");
    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = json.decode(response.body);

        if (data["success"] == true && data['details'] != null) {
          // Return `details` as a list of maps directly
          return List<Map<String, dynamic>>.from(data['details'])
              .where((item) => item["imageUrl"] != null)
              .toList();
        } else {
          throw Exception('Unexpected JSON structure or missing data');
        }
      } else {
        throw Exception('Failed to load images, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getSliderImages: $e");
      throw Exception("Error in getSliderImages: $e");
    }
  }
  // Stream: Continuously fetch all news

  // SEARCH: Search in all news and activities
  Future<List<Map<String, dynamic>>> searchNews(String searchQuery) async {
    if (searchQuery.trim().isEmpty) {
      return [];
    }

    List<Map<String, dynamic>> allResults = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/news/activi?page=$currentPage&search=${Uri.encodeComponent(searchQuery)}&paginate=50");
        print("Searching page $currentPage for: $searchQuery");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pageResults = List<Map<String, dynamic>>.from(data['details']['docs']);
            allResults.addAll(pageResults);

            int totalPages = data['details']['pages'] ?? 1;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("Search: Fetched page ${currentPage - 1} of $totalPages, total results: ${allResults.length}");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Search failed, status code: ${response.statusCode}');
        }
      }

      print("Search complete! Total results: ${allResults.length}");
      return allResults;
    } catch (e) {
      print("Error in searchNews: $e");
      throw Exception("Error in searchNews: $e");
    }
  }

  // GET: Get Activities by Category - Fetches all pages automatically
  Future<List<Map>> getActivitiesByCategory(String category) async {
    List<Map<String, dynamic>> allActivities = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/news/activi?page=$currentPage&search=${Uri.encodeComponent(category)}&paginate=50");
        print("Fetching $category activities page $currentPage");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pageActivities = List<Map<String, dynamic>>.from(data['details']['docs']);
            allActivities.addAll(pageActivities);

            int totalPages = data['details']['pages'] ?? 1;
            int totalDocs = data['details']['total'] ?? 0;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("getActivitiesByCategory ($category): Fetched page ${currentPage - 1} of $totalPages, total items: ${allActivities.length}/$totalDocs");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Failed to load $category activities, status code: ${response.statusCode}');
        }
      }

      print("getActivitiesByCategory ($category): Complete! Total activities fetched: ${allActivities.length}");
      return allActivities;
    } catch (e) {
      print("Error in getActivitiesByCategory ($category): $e");
      throw Exception("Error in getActivitiesByCategory: $e");
    }
  }

  // GET: Get ALL Activities - Fetches all pages automatically
  Future<List<Map>> getActivities() async {
    List<Map<String, dynamic>> allActivities = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/news/activi?page=$currentPage&search=&paginate=50");
        print("Fetching getActivities page $currentPage");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pageActivities = List<Map<String, dynamic>>.from(data['details']['docs']);
            allActivities.addAll(pageActivities);

            // Check if there are more pages (API returns 'pages' not 'totalPages')
            int totalPages = data['details']['pages'] ?? 1;
            int totalDocs = data['details']['total'] ?? 0;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("getActivities: Fetched page ${currentPage - 1} of $totalPages, total items: ${allActivities.length}/$totalDocs");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Failed to load activities, status code: ${response.statusCode}');
        }
      }

      print("getActivities: Complete! Total activities fetched: ${allActivities.length}");
      return allActivities;
    } catch (e) {
      print("Error in getActivities: $e");
      throw Exception("Error in getActivities: $e");
    }
  }

  // GET: Get ALL Center Activities - Fetches all pages automatically
  Future<List<Map>> getCenterActivities() async {
    List<Map<String, dynamic>> allActivities = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/News/getNewsByDepartment?department=centeractivities&page=$currentPage&paginate=50");
        print("Fetching getCenterActivities page $currentPage");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pageActivities = List<Map<String, dynamic>>.from(data['details']['docs']);
            allActivities.addAll(pageActivities);

            // Check if there are more pages (API returns 'pages' not 'totalPages')
            int totalPages = data['details']['pages'] ?? 1;
            int totalDocs = data['details']['total'] ?? 0;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("getCenterActivities: Fetched page ${currentPage - 1} of $totalPages, total items: ${allActivities.length}/$totalDocs");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Failed to load center activities, status code: ${response.statusCode}');
        }
      }

      print("getCenterActivities: Complete! Total activities fetched: ${allActivities.length}");
      return allActivities;
    } catch (e) {
      print("Error in getCenterActivities: $e");
      throw Exception("Error in getCenterActivities: $e");
    }
  }
  // GET: Get ALL Politics - Fetches all pages automatically
  Future<List<Map>> getPolitics() async {
    List<Map<String, dynamic>> allPolitics = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/News/getNewsByDepartment?department=political&page=$currentPage&paginate=50");
        print("Fetching getPolitics page $currentPage");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pagePolitics = List<Map<String, dynamic>>.from(data['details']['docs']);
            allPolitics.addAll(pagePolitics);

            // Check if there are more pages (API returns 'pages' not 'totalPages')
            int totalPages = data['details']['pages'] ?? 1;
            int totalDocs = data['details']['total'] ?? 0;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("getPolitics: Fetched page ${currentPage - 1} of $totalPages, total items: ${allPolitics.length}/$totalDocs");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Failed to load politics, status code: ${response.statusCode}');
        }
      }

      print("getPolitics: Complete! Total politics fetched: ${allPolitics.length}");
      return allPolitics;
    } catch (e) {
      print("Error in getPolitics: $e");
      throw Exception("Error in getPolitics: $e");
    }
  }
  // GET: Get ALL Magazine - Fetches all pages automatically
  Future<List<Map>> getMagazine() async {
    List<Map<String, dynamic>> allMagazine = [];
    int currentPage = 1;
    bool hasMorePages = true;

    try {
      while (hasMorePages) {
        final url = Uri.parse(
            "$baseUrl/api/News/getNewsByDepartment?department=magazine&page=$currentPage&paginate=50");
        print("Fetching getMagazine page $currentPage");

        final response = await http.get(
          url,
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          var data = json.decode(response.body);

          if (data["success"] == true && data['details'] != null && data['details']['docs'] != null) {
            List<Map<String, dynamic>> pageMagazine = List<Map<String, dynamic>>.from(data['details']['docs']);
            allMagazine.addAll(pageMagazine);

            // Check if there are more pages (API returns 'pages' not 'totalPages')
            int totalPages = data['details']['pages'] ?? 1;
            int totalDocs = data['details']['total'] ?? 0;
            hasMorePages = currentPage < totalPages;
            currentPage++;

            print("getMagazine: Fetched page ${currentPage - 1} of $totalPages, total items: ${allMagazine.length}/$totalDocs");
          } else {
            hasMorePages = false;
          }
        } else {
          throw Exception('Failed to load magazine, status code: ${response.statusCode}');
        }
      }

      print("getMagazine: Complete! Total magazine fetched: ${allMagazine.length}");
      return allMagazine;
    } catch (e) {
      print("Error in getMagazine: $e");
      throw Exception("Error in getMagazine: $e");
    }
  }
  // Stream: Continuously fetch all new
  // POST: Create Course
  Future<String> createCourse({
    required String courseName,
    required String phoneNumber,
    required String email,
    required String study,
    required String date,
    required String speciality,
    required String collage,
    required String fullName,
  }) async {
    final url = Uri.parse('$baseUrl/api/course');

    final headers = {
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "course": courseName,
      "phoneNumber": phoneNumber,
      "email": email,
      "study": study,
      "date": date,
      "speciality": speciality,
      "collage": collage,
      "fullName": fullName,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);
      var responseData =jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Course created successfully");
        print("Response: ${response.body}");
       var responseData =jsonDecode(response.body);
        return responseData["success"].toString();
      } else {
        print("Failed to create course: ${response.statusCode}");
        print("Error: ${response.body}");
        return responseData["message"];
      }
    } catch (e) {
      print("Error: $e");
      return e.toString();
    }
  }


  navigateToScreen(BuildContext context,Widget screen){
    Navigator.push(context, MaterialPageRoute(builder: (_)=>screen));
  }

  // GET: News by Department
  Future<List<dynamic>> getNewsByDepartment(String department, {int page = 1}) async {
    final url =
    Uri.parse("$baseUrl/api/News/getNewsByDepartment?department=$department&page=$page");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load news by department');
    }
  }

  // GET: Book by ID
  Future<dynamic> getBookById(String id) async {
    final url = Uri.parse("$baseUrl/api/books/byId?id=$id");
    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load book, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getBookById: $e");
      throw Exception("Error in getBookById: $e");
    }
  }

  // GET: Research by ID
  Future<dynamic> getResearchById(String id) async {
    final url = Uri.parse("$baseUrl/api/research/getResearch?id=$id");
    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load research, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getResearchById: $e");
      throw Exception("Error in getResearchById: $e");
    }
  }

  // GET: Articles with pagination
  Future<Map<String, dynamic>> getArticles({int page = 1, int paginate = 9}) async {
    final url = Uri.parse("$baseUrl/api/books/paginated?type=articles&page=$page&paginate=$paginate");

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load articles, status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getArticles: $e");
      throw Exception("Error in getArticles: $e");
    }
  }
}