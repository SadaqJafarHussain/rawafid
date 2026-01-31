import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/book_detail_screen.dart';

/// Wrapper screen that fetches book by ID and displays BookDetailScreen
/// Used when navigating from notifications
class BookDetailsFromIdScreen extends StatefulWidget {
  final String bookId;

  const BookDetailsFromIdScreen({
    Key? key,
    required this.bookId,
  }) : super(key: key);

  @override
  State<BookDetailsFromIdScreen> createState() => _BookDetailsFromIdScreenState();
}

class _BookDetailsFromIdScreenState extends State<BookDetailsFromIdScreen> {
  bool _isLoading = true;
  Map? _bookData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchBookData();
  }

  Future<void> _fetchBookData() async {
    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final response = await provider.getBookById(widget.bookId);

      if (response['success'] == true && response['details'] != null) {
        setState(() {
          _bookData = response['details'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'فشل تحميل الكتاب';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'خطأ في تحميل الكتاب: $e';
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppTheme.textLight, fontFamily: 'Cairo'),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _fetchBookData();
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

    if (_bookData == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: const Text('كتاب غير موجود'),
          backgroundColor: const Color(0xff0e1f4d),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text('الكتاب غير متوفر', style: TextStyle(color: AppTheme.textLight, fontFamily: 'Cairo', fontSize: 16)),
        ),
      );
    }

    // Display the book details screen with fetched data
    return BookDetailScreen(data: _bookData!);
  }
}
