import 'package:flutter/material.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:sizer/sizer.dart';

class BuildIconMain extends StatefulWidget {
  final String imagePath;
  final String label;
  final VoidCallback fun;
  const BuildIconMain({
    super.key,
    required this.imagePath,
    required this.label,
    required this.fun,
  });

  @override
  State<BuildIconMain> createState() => _BuildIconMainState();
}

class _BuildIconMainState extends State<BuildIconMain>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.fun,
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 28.w,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow effect
                          Container(
                            height: 11.h,
                            width: 11.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryGold.withValues(alpha:0.08),
                                  blurRadius: 10,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                          ),
                          // Main circle with gradient
                          Container(
                            height: 10.h,
                            width: 10.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.cardBackground,
                                  AppTheme.secondaryNavy,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  offset: Offset(0, 2),
                                  color: AppTheme.primaryGold.withValues(alpha:0.15),
                                  blurRadius: 8,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha:0.2),
                                  width: 2,
                                ),
                              ),
                              child: Padding(
                                padding: widget.label == "وكالة روافد نيوز"
                                    ? EdgeInsets.all(18.0)
                                    : EdgeInsets.all(14.0),
                                child: Image.asset(
                                  widget.imagePath,
                                  color: AppTheme.primaryGold,
                                ),
                              ),
                            ),
                          ),
                          // Animated ring
                          Positioned.fill(
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: 1.0 + (_controller.value * 0.1),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.primaryGold.withValues(alpha:
                                          0.5 - (_controller.value * 0.5),
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      // Label with white text
                      Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
