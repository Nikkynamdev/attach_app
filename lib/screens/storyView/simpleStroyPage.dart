import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class Story {
  final String id;
  final String mediaUrl;
  final String mediaType; // "IMAGE" or "VIDEO"
  final DateTime? createdAt;
  final bool? seen;

  Story({
    required this.id,
    required this.mediaUrl,
    required this.mediaType,
    this.createdAt,
    this.seen,
  });
}

class Listener {
  final String id;
  final String name;
  final String image;
  final bool userVerified;

  Listener({
    required this.id,
    required this.name,
    required this.image,
    this.userVerified = false,
  });
}

class StoryProgressBar extends StatefulWidget {
  final bool isVideo;
  final Duration duration;
  const StoryProgressBar({this.isVideo = false, required this.duration, super.key});

  @override
  State<StoryProgressBar> createState() => _StoryProgressBarState();
}

class _StoryProgressBarState extends State<StoryProgressBar> with TickerProviderStateMixin {
  late AnimationController _controller;

  void _initializeController() {
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller.forward();
  }

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant StoryProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.dispose();
      _initializeController();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const int segments = 100;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          clipBehavior: Clip.hardEdge,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          height: 2,
          decoration: BoxDecoration(
            color: Colors.grey.shade500,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              for (int i = 0; i < segments; i++)
                Expanded(
                  child: Container(
                    color: _controller.value * segments > i ? Colors.white : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class SimpleStoryViewPage extends StatefulWidget {
  final Listener listener;
  final List<Story> stories;
  final bool isSelf;

  const SimpleStoryViewPage({
    Key? key,
    required this.listener,
    required this.stories,
    this.isSelf = false,
  }) : super(key: key);

  @override
  State<SimpleStoryViewPage> createState() => _SimpleStoryViewPageState();
}

class _SimpleStoryViewPageState extends State<SimpleStoryViewPage> {
  late PageController _storyPageController;
  int _currentStoryIndex = 0;

  Timer? _imageTimer; // 👈 for images
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _isVideoInitialized = {};
  final Map<int, bool> _videoLoadStates = {};
  final Map<int, Duration?> _videoDurations = {};
  final Map<int, bool> _videoCompletedStates = {};
  final Map<int, bool> _videoCompletedMap = {};
  final Map<int, VoidCallback> _videoListeners = {};
  final Duration _defaultImageDuration = const Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _storyPageController = PageController();
    _markStoryAsSeen();
    _initializeStory(_currentStoryIndex);
  }

  @override
  void dispose() {
    _storyPageController.dispose();
    _disposeAllVideoControllers();
    _cancelImageTimer();
    super.dispose();
  }

  void _cancelImageTimer() {
    _imageTimer?.cancel();
    _imageTimer = null;
  }

  void _disposeAllVideoControllers() {
    _videoControllers.forEach((index, controller) {
      controller.removeListener(_videoListeners[index]!);
      controller.pause();
      controller.dispose();
    });
    _videoControllers.clear();
    _videoLoadStates.clear();
    _videoDurations.clear();
    _videoCompletedStates.clear();
    _isVideoInitialized.clear();
    _videoCompletedMap.clear();
    _videoListeners.clear();
  }

  void _disposeVideoController(int index) {
    if (_videoControllers.containsKey(index)) {
      _videoControllers[index]!.removeListener(_videoListeners[index]!);
      _videoControllers[index]!.pause();
      _videoControllers[index]!.dispose();
      _videoControllers.remove(index);
      _videoLoadStates.remove(index);
      _videoDurations.remove(index);
      _videoCompletedStates.remove(index);
      _isVideoInitialized.remove(index);
      _videoCompletedMap.remove(index);
      _videoListeners.remove(index);
    }
  }

  void _markStoryAsSeen() {
    // Implement your story seen API call here
  }

  void _createVideoListener(int storyIndex) {
    _videoListeners[storyIndex] = () {
      if (_videoControllers.containsKey(storyIndex) &&
          _videoControllers[storyIndex]!.value.isInitialized) {
        if (_videoControllers[storyIndex]!.value.position >=
            _videoControllers[storyIndex]!.value.duration &&
            !(_videoCompletedMap[storyIndex] ?? false)) {
          _handleVideoCompleted(storyIndex);
        }
      }
    };
  }

  void _handleVideoStart(int storyIndex, Duration duration) {
    setState(() {
      _videoLoadStates[storyIndex] = true;
      _videoDurations[storyIndex] = duration;
      _videoCompletedStates[storyIndex] = false;
      _isVideoInitialized[storyIndex] = true;
      _videoCompletedMap[storyIndex] = false;
    });
  }

  void _handleVideoCompleted(int storyIndex) {
    setState(() {
      _videoCompletedStates[storyIndex] = true;
      _videoCompletedMap[storyIndex] = true;
    });
    _goToNextStory();
  }

  void _initializeVideoController(int index) {
    if (widget.stories[index].mediaType != "VIDEO") return;

    if (!_videoControllers.containsKey(index)) {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.stories[index].mediaUrl),
      );

      _videoControllers[index] = controller;
      _createVideoListener(index);

      controller.initialize().then((_) {
        if (mounted) {
          _handleVideoStart(index, controller.value.duration);
          controller.play();
          controller.addListener(_videoListeners[index]!);
          setState(() {});
        }
      }).catchError((error) {
        print('Video initialization error: $error');
        _disposeVideoController(index);
        setState(() {});
      });
    } else {
      if (!_videoControllers[index]!.value.isPlaying) {
        _videoControllers[index]!.play();
      }
    }
  }

  // 👇 New method
  void _initializeStory(int index) {
    final story = widget.stories[index];
    _cancelImageTimer();

    if (story.mediaType == "VIDEO") {
      _initializeVideoController(index);
    } else {
      _imageTimer = Timer(_defaultImageDuration, () {
        if (mounted && _currentStoryIndex == index) {
          _goToNextStory();
        }
      });
    }
  }

  void _goToNextStory() {
    if (_currentStoryIndex < widget.stories.length - 1) {
      _disposeVideoController(_currentStoryIndex);
      setState(() {
        _currentStoryIndex++;
      });
      _storyPageController.jumpToPage(_currentStoryIndex);
      _markStoryAsSeen();
      _initializeStory(_currentStoryIndex);
    } else {
      Navigator.pop(context);
    }
  }

  void _goToPreviousStory() {
    if (_currentStoryIndex > 0) {
      _disposeVideoController(_currentStoryIndex);
      setState(() {
        _currentStoryIndex--;
      });
      _storyPageController.jumpToPage(_currentStoryIndex);
      _markStoryAsSeen();
      _initializeStory(_currentStoryIndex);
    } else {
      Navigator.pop(context);
    }
  }

  Widget _buildStoryProgress(Story story, int storyIndex) {
    final bool isCurrentStory = storyIndex == _currentStoryIndex;
    final bool isVideo = story.mediaType == "VIDEO";
    final bool isVideoLoaded = _videoLoadStates[storyIndex] ?? false;
    final bool isVideoCompleted = _videoCompletedStates[storyIndex] ?? false;
    final Duration? videoDuration = _videoDurations[storyIndex];
    final bool isPastStory = storyIndex < _currentStoryIndex;
    final bool isFutureStory = storyIndex > _currentStoryIndex;

    if (isPastStory || (isCurrentStory && isVideo && isVideoCompleted)) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: 2,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    if (isFutureStory) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: 2,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    if (isCurrentStory) {
      if (isVideo) {
        if (!isVideoLoaded) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 2,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        } else if (isVideoCompleted) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        } else {
          return StoryProgressBar(
            isVideo: true,
            duration: videoDuration ?? const Duration(seconds: 5),
          );
        }
      } else {
        return StoryProgressBar(
          isVideo: false,
          duration: _defaultImageDuration,
        );
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      height: 2,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            height: 36,
            width: 36,
            child: CircleAvatar(
              backgroundImage: NetworkImage(widget.listener.image),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.listener.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.listener.userVerified) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.verified, color: Colors.blue, size: 20),
                    ],
                  ],
                ),
                if (widget.stories[_currentStoryIndex].createdAt != null)
                  Text(
                    _formatTime(widget.stories[_currentStoryIndex].createdAt!),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
          // IconButton(
          //   onPressed: () => Navigator.pop(context),
          //   icon: const Icon(Icons.close, color: Colors.white),
          // ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }

  Widget _buildStoryContent(Story story, int index) {
    final bool isVideo = story.mediaType == "VIDEO";
    final bool isCurrentStory = index == _currentStoryIndex;

    if (!isVideo && _videoControllers.containsKey(index)) {
      _disposeVideoController(index);
    }

    if (isVideo && isCurrentStory) {
      _initializeVideoController(index);
    } else if (_videoControllers.containsKey(index) &&
        _videoControllers[index]!.value.isPlaying) {
      _videoControllers[index]!.pause();
    }

    return Stack(
      children: [
        if (isVideo)
          _buildVideoContent(index)
        else
          _buildImageContent(story),
        Card(
          color: Colors.transparent,
          elevation: 0,
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: _goToPreviousStory,
                  child: Container(color: Colors.black38),
                ),
              ),
              Expanded(
                child: InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: _goToNextStory,
                  child: Container(color: Colors.black38),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVideoContent(int index) {
    if (_videoControllers.containsKey(index) &&
        (_isVideoInitialized[index] ?? false)) {
      return AspectRatio(
        aspectRatio: _videoControllers[index]!.value.aspectRatio,
        child: VideoPlayer(_videoControllers[index]!),
      );
    }
    return Container(
      color: Colors.black,
      child: const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildImageContent(Story story) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Image.network(
        story.mediaUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(child: Icon(Icons.error, color: Colors.white, size: 50));
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      height: 80,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.isSelf)
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    // Implement bottom sheet for story views
                    showModalBottomSheet(
                      backgroundColor: Colors.transparent,
                      context: context,
                      builder: (context) => Container(
                        color: Colors.black,
                        child: const Center(
                          child: Text(
                            'Story Views Placeholder',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.remove_red_eye, color: Colors.white, size: 29),
                ),
                const Text('23', style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _disposeVideoController(_currentStoryIndex);
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: widget.stories.asMap().entries.map((entry) {
                    return Expanded(child: _buildStoryProgress(entry.value, entry.key));
                  }).toList(),
                ),
              ),
              _buildHeader(),
              Expanded(
                child: PageView(
                  controller: _storyPageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    _disposeVideoController(_currentStoryIndex);
                    setState(() {
                      _currentStoryIndex = index;
                    });
                    _markStoryAsSeen();
                    _initializeStory(index);
                  },
                  children: widget.stories.asMap().entries.map((entry) {
                    return _buildStoryContent(entry.value, entry.key);
                  }).toList(),
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}
