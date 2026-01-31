import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/providers/app_provider.dart';
import 'package:rawafid/screens/research_detail_screen.dart';

/// Wrapper screen that fetches research by ID and displays ResearchDetailScreen
/// Used when navigating from notifications
class ResearchDetailsFromIdScreen extends StatefulWidget {
  final String researchId;

  const ResearchDetailsFromIdScreen({
    Key? key,
    required this.researchId,
  }) : super(key: key);

  @override
  State<ResearchDetailsFromIdScreen> createState() => _ResearchDetailsFromIdScreenState();
}

class _ResearchDetailsFromIdScreenState extends State<ResearchDetailsFromIdScreen> {
  bool _isLoading = true;
  Map? _researchData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchResearchData();
  }

  Future<void> _fetchResearchData() async {
    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final response = await provider.getResearchById(widget.researchId);

      if (response['success'] == true && response['details'] != null) {
        setState(() {
          _researchData = response['details'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'فشل تحميل البحث';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'خطأ في تحميل البحث: $e';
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
                  _fetchResearchData();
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

    if (_researchData == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: const Text('بحث غير موجود'),
          backgroundColor: const Color(0xff0e1f4d),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text('البحث غير متوفر', style: TextStyle(color: AppTheme.textLight, fontFamily: 'Cairo', fontSize: 16)),
        ),
      );
    }

    // Display the research details screen with fetched data
    return ResearchDetailScreen(data: _researchData!);
  }
}
