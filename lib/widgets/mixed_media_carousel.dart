import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class MixedMediaCarousel extends StatefulWidget {
  final List<String> mediaUrls;
  final String baseUrl;
  final String? heroTag; // Optional hero tag for smooth transitions

  const MixedMediaCarousel({
    required this.mediaUrls,
    required this.baseUrl,
    this.heroTag,
    super.key,
  });

  @override
  State<MixedMediaCarousel> createState() => _MixedMediaCarouselState();
}

class _MixedMediaCarouselState extends State<MixedMediaCarousel> {
  final CarouselSliderController _controller = CarouselSliderController();
  int _current = 0;
  final int maxIndicators = 5;

  // Keep track of video controllers for each video
  Map<int, VideoPlayerController> _videoControllers = {};
  Map<int, bool> _videoInitialized = {};
  Map<int, bool> _videoPlaying = {};

  @override
  void initState() {
    super.initState();
    _initializeVideos();
  }

  @override
  void dispose() {
    // Pause and dispose all video controllers asynchronously to prevent ANR
    for (final controller in _videoControllers.values) {
      try {
        // Pause first to stop any network activity
        controller.pause();
        // Dispose asynchronously to avoid blocking main thread
        Future.microtask(() {
          try {
            controller.dispose();
          } catch (e) {
            print('Error disposing video controller: $e');
          }
        });
      } catch (e) {
        print('Error pausing video controller: $e');
      }
    }
    _videoControllers.clear();
    super.dispose();
  }

  bool _isVideoFile(String filename) {
    final lowerFilename = filename.toLowerCase();
    return lowerFilename.endsWith('.mp4') ||
           lowerFilename.endsWith('.mov') ||
           lowerFilename.endsWith('.avi') ||
           lowerFilename.endsWith('.webm') ||
           lowerFilename.endsWith('.m4v') ||
           lowerFilename.endsWith('.mkv');
  }

  void _initializeVideos() {
    for (int i = 0; i < widget.mediaUrls.length; i++) {
      final mediaUrl = widget.mediaUrls[i];

      if (_isVideoFile(mediaUrl)) {
        final fullUrl = (mediaUrl.startsWith('http://') || mediaUrl.startsWith('https://'))
            ? mediaUrl
            : '${widget.baseUrl}/$mediaUrl';

        final controller = VideoPlayerController.networkUrl(Uri.parse(fullUrl));
        _videoControllers[i] = controller;
        _videoInitialized[i] = false;
        _videoPlaying[i] = false;

        // Add timeout to prevent hanging on network issues
        controller.initialize().timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            print('Video $i initialization timed out');
            throw Exception('Video initialization timed out');
          },
        ).then((_) {
          if (mounted) {
            setState(() {
              _videoInitialized[i] = true;
            });
            controller.setLooping(true);
            // Auto-play only the first video
            if (i == 0) {
              controller.play();
              _videoPlaying[i] = true;
            }
          }
        }).catchError((error) {
          print('Error initializing video $i: $error');
          // Mark as not initialized so UI shows placeholder
          if (mounted) {
            setState(() {
              _videoInitialized[i] = false;
            });
          }
        });
      }
    }
  }

  void _toggleVideoPlayback(int index) {
    final controller = _videoControllers[index];
    if (controller != null) {
      setState(() {
        if (_videoPlaying[index] == true) {
          controller.pause();
          _videoPlaying[index] = false;
        } else {
          controller.play();
          _videoPlaying[index] = true;
        }
      });
    }
  }

  void _openFullscreen(int index) {
    final controller = _videoControllers[index];
    if (controller == null) return;

    // Get current playback position
    final currentPosition = controller.value.position;
    final wasPlaying = _videoPlaying[index] ?? false;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _FullscreenVideoPlayer(
          videoController: controller,
          initialPosition: currentPosition,
          wasPlaying: wasPlaying,
        ),
      ),
    ).then((_) {
      // Refresh state when returning from fullscreen
      if (mounted) {
        setState(() {
          _videoPlaying[index] = controller.value.isPlaying;
        });
      }
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _current = index;
    });

    // Pause all videos except the current one
    _videoControllers.forEach((key, controller) {
      if (key != index && _videoPlaying[key] == true) {
        controller.pause();
        _videoPlaying[key] = false;
      }
    });

    // Auto-play current video if it's initialized
    if (_videoControllers.containsKey(index) && _videoInitialized[index] == true) {
      _videoControllers[index]?.play();
      _videoPlaying[index] = true;
    }
  }

  Widget _buildMediaItem(String mediaUrl, int index) {
    final isVideo = _isVideoFile(mediaUrl);

    if (isVideo) {
      return _buildVideoItem(index);
    } else {
      return _buildImageItem(mediaUrl, index);
    }
  }

  Widget _buildVideoItem(int index) {
    final controller = _videoControllers[index];
    final isInitialized = _videoInitialized[index] ?? false;
    final isPlaying = _videoPlaying[index] ?? false;

    if (controller == null || !isInitialized) {
      return Container(
        height: 250,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Container(
      height: 250,
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
          // Play/Pause overlay
          GestureDetector(
            onTap: () => _toggleVideoPlayback(index),
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: AnimatedOpacity(
                  opacity: isPlaying ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Video indicator badge
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_circle_outline, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'فيديو',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          // Video controls at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: Colors.black54,
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: () => _toggleVideoPlayback(index),
                  ),
                  Expanded(
                    child: VideoProgressIndicator(
                      controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Color(0xFF0e1f4d),
                        bufferedColor: Colors.grey,
                        backgroundColor: Colors.white30,
                      ),
                    ),
                  ),
                  // Fullscreen button
                  IconButton(
                    icon: const Icon(
                      Icons.fullscreen,
                      color: Colors.white,
                    ),
                    onPressed: () => _openFullscreen(index),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageItem(String mediaUrl, int index) {
    final fullUrl = (mediaUrl.startsWith('http://') || mediaUrl.startsWith('https://'))
        ? mediaUrl
        : '${widget.baseUrl}/$mediaUrl';

    final imageWidget = Image.network(
      fullUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[300],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              color: Color(0xFF0e1f4d),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Image.asset('assets/images/place.jpg', fit: BoxFit.cover);
      },
    );

    // Wrap first image in Hero if heroTag is provided
    final child = (widget.heroTag != null && index == 0)
        ? Hero(
            tag: widget.heroTag!,
            child: imageWidget,
          )
        : imageWidget;

    return Container(
      height: 250,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    int indicatorCount = widget.mediaUrls.length <= maxIndicators
        ? widget.mediaUrls.length
        : maxIndicators;
    int pageIndex = _current % maxIndicators;

    List<Widget> mediaSlides = widget.mediaUrls.asMap().entries.map((entry) {
      int index = entry.key;
      String mediaUrl = entry.value;

      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _buildMediaItem(mediaUrl, index),
        ),
      );
    }).toList();

    return Column(
      children: [
        CarouselSlider(
          items: mediaSlides,
          carouselController: _controller,
          options: CarouselOptions(
            autoPlayAnimationDuration: const Duration(seconds: 2),
            viewportFraction: 0.9,
            height: 250,
            autoPlay: false, // Disable auto-play to avoid conflicts with video playback
            enlargeCenterPage: true,
            onPageChanged: (index, reason) {
              _onPageChanged(index);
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
                  color: const Color(0xFF07112C)
                      .withOpacity(pageIndex == index ? 0.9 : 0.4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// Fullscreen video player widget for carousel
class _FullscreenVideoPlayer extends StatefulWidget {
  final VideoPlayerController videoController;
  final Duration initialPosition;
  final bool wasPlaying;

  const _FullscreenVideoPlayer({
    Key? key,
    required this.videoController,
    required this.initialPosition,
    required this.wasPlaying,
  }) : super(key: key);

  @override
  State<_FullscreenVideoPlayer> createState() => _FullscreenVideoPlayerState();
}

class _FullscreenVideoPlayerState extends State<_FullscreenVideoPlayer> {
  bool _showControls = true;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _setupFullscreen();
  }

  Future<void> _setupFullscreen() async {
    // Set landscape orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Hide system UI
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Seek to the initial position
    await widget.videoController.seekTo(widget.initialPosition);

    // Resume playback if it was playing
    if (widget.wasPlaying) {
      widget.videoController.play();
      setState(() {
        _isPlaying = true;
      });
    }

    // Listen to video state changes
    widget.videoController.addListener(_videoListener);
  }

  void _videoListener() {
    if (mounted) {
      final isPlaying = widget.videoController.value.isPlaying;
      if (_isPlaying != isPlaying) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }
    }
  }

  @override
  void dispose() {
    widget.videoController.removeListener(_videoListener);
    _restoreOrientation();
    super.dispose();
  }

  Future<void> _restoreOrientation() async {
    // Restore portrait orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Show system UI
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      widget.videoController.pause();
    } else {
      widget.videoController.play();
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _exitFullscreen() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video player
            Center(
              child: AspectRatio(
                aspectRatio: widget.videoController.value.aspectRatio,
                child: VideoPlayer(widget.videoController),
              ),
            ),

            // Controls overlay
            if (_showControls)
              AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  color: Colors.black38,
                  child: Stack(
                    children: [
                      // Top bar with exit button
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.arrow_forward, color: Colors.white),
                                  onPressed: _exitFullscreen,
                                ),
                                Spacer(),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Center play/pause button
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      ),

                      // Bottom controls
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Progress bar
                                VideoProgressIndicator(
                                  widget.videoController,
                                  allowScrubbing: true,
                                  colors: const VideoProgressColors(
                                    playedColor: Color(0xFF0e1f4d),
                                    bufferedColor: Colors.grey,
                                    backgroundColor: Colors.white30,
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                ),
                                // Control buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        _isPlaying ? Icons.pause : Icons.play_arrow,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                      onPressed: _togglePlayPause,
                                    ),
                                    SizedBox(width: 20),
                                    IconButton(
                                      icon: Icon(
                                        Icons.replay_10,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                      onPressed: () {
                                        final currentPosition = widget.videoController.value.position;
                                        widget.videoController.seekTo(
                                          currentPosition - Duration(seconds: 10),
                                        );
                                      },
                                    ),
                                    SizedBox(width: 20),
                                    IconButton(
                                      icon: Icon(
                                        Icons.forward_10,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                      onPressed: () {
                                        final currentPosition = widget.videoController.value.position;
                                        widget.videoController.seekTo(
                                          currentPosition + Duration(seconds: 10),
                                        );
                                      },
                                    ),
                                    SizedBox(width: 20),
                                    IconButton(
                                      icon: Icon(
                                        Icons.fullscreen_exit,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                      onPressed: _exitFullscreen,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
