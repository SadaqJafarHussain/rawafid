import 'package:flutter/material.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/book_details_from_id_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:shimmer/shimmer.dart';

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({Key? key}) : super(key: key);

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  int _currentPage = 1;
  final int _itemsPerPage = 9;
  List<Map<String, dynamic>> _articles = [];
  final Set<String> _loadedArticleIds = {};
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _hasMoreData = true;
  String? _errorMessage;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadArticles();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMoreData && !_isLoading) {
        _loadMoreArticles();
      }
    }
  }

  Future<void> _loadArticles() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
      _currentPage = 1;
      _articles = [];
      _loadedArticleIds.clear();
      _hasMoreData = true;
    });

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final response = await provider.getArticles(
        page: _currentPage,
        paginate: _itemsPerPage,
      );

      if (response['success'] == true && response['details'] != null) {
        final docs = response['details']['docs'] as List;
        final articles = docs.cast<Map<String, dynamic>>();

        // Track loaded article IDs
        for (var article in articles) {
          if (article['id'] != null) {
            final id = article['id'].toString();
            _loadedArticleIds.add(id);
          }
        }

        setState(() {
          _articles = articles;
          _isLoading = false;
          _hasMoreData = docs.length >= _itemsPerPage;
        });
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = response['message'] ?? 'فشل تحميل المقالات';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'خطأ في تحميل المقالات: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreArticles() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final response = await provider.getArticles(
        page: _currentPage + 1,
        paginate: _itemsPerPage,
      );

      if (response['success'] == true && response['details'] != null) {
        final docs = response['details']['docs'] as List;
        final newArticles = docs.cast<Map<String, dynamic>>();

        // Filter out duplicates
        final uniqueArticles = <Map<String, dynamic>>[];
        for (var article in newArticles) {
          final articleId = article['id']?.toString();

          if (articleId != null && !_loadedArticleIds.contains(articleId)) {
            uniqueArticles.add(article);
            _loadedArticleIds.add(articleId);
          }
        }

        setState(() {
          _currentPage++;
          if (uniqueArticles.isNotEmpty) {
            _articles.addAll(uniqueArticles);
          }
          _isLoadingMore = false;
          // If we got fewer unique articles than requested, we're likely at the end
          _hasMoreData = docs.length >= _itemsPerPage && uniqueArticles.isNotEmpty;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text(
          'المقالات والدراسات',
          style: TextStyle(
            color: AppTheme.textLight,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        backgroundColor: AppTheme.primaryNavy,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppTheme.primaryGold),
      ),
      body: _isLoading
          ? _buildLoadingState()
          : _hasError
              ? _buildErrorState()
              : _buildArticlesList(),
    );
  }

  Widget _buildLoadingState() {
    return GridView.builder(
      padding: EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 14,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.white,
                      ),
                      SizedBox(height: 6),
                      Container(
                        width: 80,
                        height: 12,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              _errorMessage ?? 'حدث خطأ غير متوقع',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadArticles,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGold,
                foregroundColor: Colors.white,
              ),
              child: Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticlesList() {
    if (_articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            SizedBox(height: 16),
            Text(
              'لا توجد مقالات',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(8, 8, 8, _isLoadingMore || !_hasMoreData ? 80 : 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _articles.length + (_isLoadingMore || !_hasMoreData ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _articles.length) {
          // Loading indicator or end message
          if (_isLoadingMore) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  color: AppTheme.primaryNavy,
                ),
              ),
            );
          } else if (!_hasMoreData) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: AppTheme.primaryNavy.withOpacity(0.5),
                      size: 32,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'تم عرض جميع المقالات',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }

        final article = _articles[index];
        // Alternate between tall and short cards for Pinterest effect
        final bool isTall = index % 3 == 0;
        return _buildArticleCard(article, isTall);
      },
    );
  }

  Widget _buildArticleCard(Map<String, dynamic> article, bool isTall) {
    final title = article['title'] ?? 'بدون عنوان';
    final imageUrl = article['imageUrl'];
    final articleId = article['id'];

    // Calculate height based on whether it's tall or short
    final double cardHeight = isTall ? 280 : 200;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (articleId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookDetailsFromIdScreen(
                  bookId: articleId,
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: cardHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background Image
                imageUrl != null
                    ? Image.network(
                        'https://rawafed.org/api/files/Books/$imageUrl',
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.primaryNavy,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppTheme.primaryNavy,
                                  AppTheme.secondaryNavy,
                                  AppTheme.secondaryNavy,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.article_rounded,
                                color: Colors.white.withOpacity(0.3),
                                size: 60,
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.primaryNavy,
                              AppTheme.secondaryNavy,
                              AppTheme.secondaryNavy,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.article_rounded,
                            color: Colors.white.withOpacity(0.3),
                            size: 60,
                          ),
                        ),
                      ),
                // Gradient overlay for better text readability
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.8),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                // Text overlay at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title
                        Text(
                          textDirection: TextDirection.rtl,
                          title,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.3,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                offset: Offset(0, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          maxLines: isTall ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                // Small badge at top
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryGold.withOpacity(0.9),
                          AppTheme.primaryGold.withOpacity(0.9),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.article_outlined,
                          color: Colors.white,
                          size: 10,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'مقالة',
                          style: TextStyle(
                            fontSize: 8.sp,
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
          ),
        ),
      ),
    );
  }

}
