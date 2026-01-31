import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/news_details_screen.dart';

/// Wrapper screen that fetches news by ID and displays NewsDetailsScreen
/// Used when navigating from notifications
class NewsDetailsFromIdScreen extends StatefulWidget {
  final String newsId;

  const NewsDetailsFromIdScreen({
    Key? key,
    required this.newsId,
  }) : super(key: key);

  @override
  State<NewsDetailsFromIdScreen> createState() => _NewsDetailsFromIdScreenState();
}

class _NewsDetailsFromIdScreenState extends State<NewsDetailsFromIdScreen> {
  bool _isLoading = true;
  Map? _newsData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchNewsData();
  }

  Future<void> _fetchNewsData() async {
    try {
      print("NewsDetailsFromIdScreen: Fetching news with ID: ${widget.newsId}");
      final provider = Provider.of<AppProvider>(context, listen: false);
      final response = await provider.getNewsById(widget.newsId);

      print("NewsDetailsFromIdScreen: Response received: $response");
      print("NewsDetailsFromIdScreen: Response type: ${response.runtimeType}");
      print("NewsDetailsFromIdScreen: Has success key: ${response.containsKey('success')}");
      print("NewsDetailsFromIdScreen: Success value: ${response['success']}");
      print("NewsDetailsFromIdScreen: Has details key: ${response.containsKey('details')}");
      print("NewsDetailsFromIdScreen: Details value: ${response['details']}");

      if (response['success'] == true && response['details'] != null) {
        print("NewsDetailsFromIdScreen: Successfully loaded news data");
        setState(() {
          _newsData = response['details'];
          _isLoading = false;
        });
      } else {
        print("NewsDetailsFromIdScreen: Response validation failed - success: ${response['success']}, details: ${response['details']}");
        // Show backend's error message if available
        final errorMessage = response['message'] ?? 'Failed to load news';
        setState(() {
          _error = errorMessage == 'can not get news not found'
              ? 'هذا الخبر غير موجود أو تم حذفه'
              : errorMessage;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("NewsDetailsFromIdScreen: Exception caught: $e");
      setState(() {
        _error = 'Error loading news: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: const Text('تحميل...'),
          backgroundColor: const Color(0xff0e1f4d),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGold),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: const Text('خطأ'),
          backgroundColor: const Color(0xff0e1f4d),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppTheme.textLight, fontFamily: 'Cairo'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _fetchNewsData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.white,
                ),
                child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
              ),
            ],
          ),
        ),
      );
    }

    if (_newsData == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: const Text('خبر غير موجود'),
          backgroundColor: const Color(0xff0e1f4d),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text('الخبر غير متوفر', style: TextStyle(color: AppTheme.textLight, fontFamily: 'Cairo', fontSize: 16)),
        ),
      );
    }

    // Display the news details screen with fetched data
    return NewsDetailsScreen(data: _newsData!);
  }
}
