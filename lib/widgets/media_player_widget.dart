import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Widget that displays either an image or video based on the media type
class MediaPlayerWidget extends StatefulWidget {
  final String mediaType; // "image" or "video"
  final List mediaUrls; // List of media URLs
  final String baseUrl; // Base URL for media files

  const MediaPlayerWidget({
    Key? key,
    required this.mediaType,
    required this.mediaUrls,
    required this.baseUrl,
  }) : super(key: key);

  @override
  State<MediaPlayerWidget> createState() => _MediaPlayerWidgetState();
}

class _MediaPlayerWidgetState extends State<MediaPlayerWidget> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isPlaying = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    if (widget.mediaType == 'video' && widget.mediaUrls.isNotEmpty) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      // Check if URL is already complete (starts with http/https)
      final mediaUrl = widget.mediaUrls[0];
      final videoUrl = (mediaUrl.startsWith('http://') || mediaUrl.startsWith('https://'))
          ? mediaUrl
          : '${widget.baseUrl}/${mediaUrl}';
      print('Initializing video: $videoUrl');

      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await _videoController!.initialize();

      setState(() {
        _isVideoInitialized = true;
      });

      // Auto-play the video
      _videoController!.play();
      setState(() {
        _isPlaying = true;
      });

      // Loop the video
      _videoController!.setLooping(true);
    } catch (e) {
      print('Error initializing video: $e');
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_videoController != null) {
      if (_isPlaying) {
        _videoController!.pause();
      } else {
        _videoController!.play();
      }
      setState(() {
        _isPlaying = !_isPlaying;
      });
    }
  }

  void _openFullscreen() {
    if (_videoController == null) return;

    // Get current playback position
    final currentPosition = _videoController!.value.position;
    final wasPlaying = _isPlaying;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _FullscreenVideoPlayer(
          videoController: _videoController!,
          initialPosition: currentPosition,
          wasPlaying: wasPlaying,
        ),
      ),
    ).then((_) {
      // Refresh state when returning from fullscreen
      if (mounted) {
        setState(() {
          _isPlaying = _videoController!.value.isPlaying;
        });
      }
    });
  }

  void _showPlaybackSpeedMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'سرعة التشغيل',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              ...[ 0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                return ListTile(
                  title: Text(
                    '${speed}x',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: speed == _playbackSpeed ? FontWeight.bold : FontWeight.normal,
                      color: speed == _playbackSpeed ? Color(0xFF0e1f4d) : Colors.black,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _playbackSpeed = speed;
                      _videoController?.setPlaybackSpeed(speed);
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mediaType == 'video') {
      return _buildVideoPlayer();
    } else {
      return _buildImageView();
    }
  }

  Widget _buildVideoPlayer() {
    if (widget.mediaUrls.isEmpty) {
      return _buildPlaceholder();
    }

    if (!_isVideoInitialized) {
      return Container(
        height: 250,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Container(
      height: 250,
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Video player
          Center(
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
          ),

          // Play/Pause button overlay
          GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: AnimatedOpacity(
                  opacity: _isPlaying ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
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
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: _togglePlayPause,
                  ),
                  Expanded(
                    child: VideoProgressIndicator(
                      _videoController!,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Color(0xFF0e1f4d),
                        bufferedColor: Colors.grey,
                        backgroundColor: Colors.white30,
                      ),
                    ),
                  ),
                  // Speed control button
                  IconButton(
                    icon: const Icon(
                      Icons.speed,
                      color: Colors.white,
                    ),
                    onPressed: _showPlaybackSpeedMenu,
                  ),
                  // Fullscreen button
                  IconButton(
                    icon: const Icon(
                      Icons.fullscreen,
                      color: Colors.white,
                    ),
                    onPressed: _openFullscreen,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageView() {
    if (widget.mediaUrls.isEmpty) {
      return _buildPlaceholder();
    }

    // Check if URL is already complete (starts with http/https)
    final mediaUrl = widget.mediaUrls[0];
    final imageUrl = (mediaUrl.startsWith('http://') || mediaUrl.startsWith('https://'))
        ? mediaUrl
        : '${widget.baseUrl}/${mediaUrl}';

    return Container(
      height: 250,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Image.network(
          imageUrl,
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
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Image loading error: $error');
            return _buildPlaceholder();
          },
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 250,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Image.asset(
          'assets/images/place.jpg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

// Fullscreen video player widget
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
