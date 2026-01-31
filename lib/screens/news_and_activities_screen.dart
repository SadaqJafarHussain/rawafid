
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/news_details_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart' as intl;

class NewsActivitiesScreen extends StatefulWidget {
  final String title;
  final Future<List<Map>> Function(AppProvider)? fetchData;
  final List? news;

  NewsActivitiesScreen({
    required this.title,
    this.fetchData,
    this.news,
    super.key,
  });

  @override
  State<NewsActivitiesScreen> createState() => _NewsActivitiesScreenState();
}

class _NewsActivitiesScreenState extends State<NewsActivitiesScreen> {
  List _filteredNews = [];
  List _allNews = [];
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.news != null) {
      _allNews = widget.news!;
      _filteredNews = widget.news!;
    } else if (widget.fetchData != null) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final data = await widget.fetchData!(provider);

      setState(() {
        _allNews = data;
        _filteredNews = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'فشل تحميل البيانات. حاول مرة أخرى.';
        _isLoading = false;
      });
    }
  }

  void _filterNews(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredNews = _allNews;
      } else {
        _filteredNews = _allNews.where((item) {
          final title = item['title']?.toString().toLowerCase() ?? '';
          final content = item['newsContent']?.toString().toLowerCase() ?? '';
          final searchLower = query.toLowerCase();
          return title.contains(searchLower) || content.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            fontFamily: 'Cairo',
          ),
        ),
        backgroundColor: AppTheme.primaryNavy,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.primaryNavy,
                    strokeWidth: 3,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'جاري تحميل ${widget.title}...',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textLight,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            )
          : _hasError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red.shade400,
                      ),
                      SizedBox(height: 16),
                      Text(
                        _errorMessage ?? 'حدث خطأ',
                        style: TextStyle(
                          color: AppTheme.textGray,
                          fontSize: 14.sp,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _loadData,
                        icon: Icon(Icons.refresh),
                        label: Text('إعادة المحاولة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGold,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    // Filter news items to only include those with valid data
    final validNews = _filteredNews.where((item) {
      if (item == null) return false;
      return true;
    }).toList();

    if (validNews.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchQuery.isEmpty ? Icons.inbox_outlined : Icons.search_off,
              size: 80,
              color: AppTheme.primaryGold.withValues(alpha: 0.3),
            ),
            SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'لا توجد بيانات متاحة حالياً' : 'لا توجد نتائج للبحث',
              style: TextStyle(
                color: AppTheme.textGray,
                fontSize: 14.sp,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search Bar
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.secondaryNavy,
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: TextField(
              onChanged: _filterNews,
              style: TextStyle(color: AppTheme.textLight, fontFamily: 'Cairo'),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primaryGold),
                hintText: "ابحث في ${widget.title}",
                hintStyle: TextStyle(
                  fontSize: 13.sp,
                  color: AppTheme.textGray,
                  fontFamily: 'Cairo',
                ),
                fillColor: AppTheme.cardBackground,
                filled: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryGold.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryGold.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryGold, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
        // Grid View
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: validNews.length,
            itemBuilder: (context, index) {
              final newsItem = validNews[index];
              return _buildNewsCard(newsItem);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNewsCard(Map newsItem) {
    final title = newsItem['title'] ?? 'بدون عنوان';
    final content = newsItem['newsContent'] ?? '';
    final createdAt = newsItem['createdAt'];

    // Get first image from backgroundImageUrl array
    String? imageUrl;
    if (newsItem['backgroundImageUrl'] != null) {
      if (newsItem['backgroundImageUrl'] is List &&
          (newsItem['backgroundImageUrl'] as List).isNotEmpty) {
        imageUrl = (newsItem['backgroundImageUrl'] as List).first;
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewsDetailsScreen(data: newsItem),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.primaryGold.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    child: imageUrl != null
                        ? Image.network(
                            'https://rawafed.org/api/files/News/$imageUrl',
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 140,
                                color: AppTheme.secondaryNavy,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppTheme.primaryGold,
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 140,
                                color: AppTheme.secondaryNavy,
                                child: Icon(
                                  Icons.newspaper_rounded,
                                  color: AppTheme.textGray,
                                  size: 50,
                                ),
                              );
                            },
                          )
                        : Container(
                            height: 140,
                            color: AppTheme.secondaryNavy,
                            child: Icon(
                              Icons.newspaper_rounded,
                              color: AppTheme.textGray,
                              size: 50,
                            ),
                          ),
                  ),
                  // Date badge
                  if (createdAt != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Colors.white,
                              size: 10,
                            ),
                            SizedBox(width: 3),
                            Text(
                              intl.DateFormat('dd/MM').format(
                                DateTime.parse(createdAt),
                              ),
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title only
                    Text(
                      textDirection: TextDirection.rtl,
                      title,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textLight,
                        fontFamily: 'Cairo',
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 12),
                    // Read more button
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'اقرأ المزيد',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
