import 'package:attach/componant/circule_button.dart';
import 'package:attach/componant/online_user_Image_widget.dart';
import 'package:attach/componant/storyProgress.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/home_data_responce_model.dart';
import 'package:attach/modles/otp_responce.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/other/date_time_manager.dart';
import 'package:attach/providers/chatProvider.dart';
import 'package:attach/providers/story_provider.dart';
import 'package:attach/providers/videoCallProvider.dart';
import 'package:attach/screens/home_sub_screen/story_view_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../api/storyApi.dart';
import '../../providers/audio call provider.dart';


class StoryViewPage extends StatefulWidget {
  final Map? data;
  final String? storyId;
  final bool self;
  const StoryViewPage({
    this.storyId,
    this.self = false,
    required this.data,
    super.key,
  });

  @override
  State<StoryViewPage> createState() => _StoryViewPageState();
}

class _StoryViewPageState extends State<StoryViewPage> {
  final Map<int, bool> _videoLoadStates = {};
  final Map<int, Duration?> _videoDurations = {};
  final Map<int, bool> _videoCompletedStates = {};
  final Map<int, VideoPlayerController> _videoControllers = {};
  final Map<int, bool> _isVideoInitialized = {};
  final Map<int, bool> _videoCompletedMap = {};
  final Map<int, VoidCallback> _videoListeners = {};

  @override
  void initState() {
    super.initState();
    var p = Provider.of<StoryProvider>(context, listen: false);
    var indext = p.story.indexWhere(
          (element) => element.listener?.id == widget.storyId,
    );
    p.setUser(context, curruntUserIndex: indext);
  }

  @override
  void dispose() {
    _videoControllers.forEach((key, controller) {
      controller.removeListener(_videoListeners[key]!);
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

    var p = Provider.of<StoryProvider>(context, listen: false);
    p.clear();
    super.dispose();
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

  bool _isVideoLoaded(int storyIndex) {
    return _videoLoadStates[storyIndex] ?? false;
  }

  Duration? _getVideoDuration(int storyIndex) {
    return _videoDurations[storyIndex];
  }

  bool _isVideoCompleted(int storyIndex) {
    return _videoCompletedStates[storyIndex] ?? false;
  }

  void disposeVideoController(int storyIndex) {
    if (_videoControllers.containsKey(storyIndex)) {
      _videoControllers[storyIndex]!
          .removeListener(_videoListeners[storyIndex]!);
      _videoControllers[storyIndex]!.pause();
      _videoControllers[storyIndex]!.dispose();
      _videoControllers.remove(storyIndex);
      _videoLoadStates.remove(storyIndex);
      _videoDurations.remove(storyIndex);
      _videoCompletedStates.remove(storyIndex);
      _isVideoInitialized.remove(storyIndex);
      _videoCompletedMap.remove(storyIndex);
      _videoListeners.remove(storyIndex);
    }
  }

  ///Fixed ProgressBar Logic
  Widget _buildStoryProgress(
      Story story, int storyIndex, int userIndex, StoryProvider p) {
    final bool isCurrentStory = story.id == p.getCurruntStory()?.id;
    final bool isVideo = story.mediaType == "VIDEO";
    final bool isVideoLoaded = _isVideoLoaded(storyIndex);
    final bool isVideoCompleted = _isVideoCompleted(storyIndex);
    final Duration? videoDuration = _getVideoDuration(storyIndex);

    final bool isPastStory = storyIndex < p.curruntStory!;

    final bool isFutureStory = storyIndex > p.curruntStory!;

    final bool isSeenStory = story.seen ?? false;


    if(isPastStory){
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: SC.from_width(2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    if(isFutureStory){
      // Case 3: Future story → empty
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: SC.from_width(2),
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    // Case 1: Already seen (past story or completed)
    if (!isCurrentStory &&
        (isVideoCompleted)) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        height: SC.from_width(2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }

    // Case 2: Current story
    if (isCurrentStory) {
      if (isVideo) {
        if (!isVideoLoaded) {
          // Not started → empty
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: SC.from_width(2),
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        } else if (isVideoCompleted) {
          // Completed → full white
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: SC.from_width(2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        } else {
          // Playing → orange progress
          return StoryProgressBar(
            duration: videoDuration ?? const Duration(seconds: 5),
          );
        }
      } else {
        // Image story → timer-based progress
        return StoryProgressBar(
          duration: p.timerDuration,
        );
      }
    }

    // Case 3: Future story → empty
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      height: SC.from_width(2),
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildStoryWidget({
    required Story story,
    required bool isVideo,
    required int storyIndex,
    required BuildContext context,
    required bool isCurrentStory,
  }) {
    if (!isVideo && _videoControllers.containsKey(storyIndex)) {
      disposeVideoController(storyIndex);
    }

    if (isVideo && isCurrentStory) {
      if (!_videoControllers.containsKey(storyIndex)) {
        final url = story.imageOrVideo;
        if (url == null || url.isEmpty) {
          return const Center(child: Icon(Icons.error));
        }
        _videoControllers[storyIndex] =
            VideoPlayerController.networkUrl(Uri.parse(url));

        _createVideoListener(storyIndex);

        _videoControllers[storyIndex]!.initialize().then((_) {
          if (_videoControllers.containsKey(storyIndex)) {
            Provider.of<StoryProvider>(context, listen: false).resetTime(
              context,
              duration: _videoControllers[storyIndex]!.value.duration,
            );
            _handleVideoStart(
                storyIndex, _videoControllers[storyIndex]!.value.duration);
            _videoControllers[storyIndex]!.play();
            _videoControllers[storyIndex]!
                .addListener(_videoListeners[storyIndex]!);
            setState(() {});
          }
        }).catchError((error) {
          print('Video init error for storyIndex $storyIndex: $error');
          disposeVideoController(storyIndex);
          setState(() {});
        });
      } else {
        if (!_videoControllers[storyIndex]!.value.isPlaying) {
          _videoControllers[storyIndex]!.play();
        }
      }
    } else {
      if (_videoControllers.containsKey(storyIndex) &&
          _videoControllers[storyIndex]!.value.isPlaying) {
        _videoControllers[storyIndex]!.pause();
      }
    }


    // seen story
    StoryApi().seenStory(storyId:story.id!);

    return Stack(
      children: [
        Consumer<StoryProvider>(
          builder: (context, p, child) {
            if (isVideo) {
              return Container(
                alignment: Alignment.center,
                child: _videoControllers.containsKey(storyIndex) &&
                    (_isVideoInitialized[storyIndex] ?? false)
                    ? AspectRatio(
                  aspectRatio:
                  _videoControllers[storyIndex]!.value.aspectRatio,
                  child: VideoPlayer(_videoControllers[storyIndex]!),
                )
                    : const Center(child: CircularProgressIndicator()),
              );
            }
            return Container(
              alignment: Alignment.center,
              child: Image.network(
                story.imageOrVideo ?? '',
                errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.error)),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            );
          },
        ),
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
                  onTap: () {
                    Provider.of<StoryProvider>(context, listen: false)
                        .previousPage();
                  },
                  child: Container(color: Colors.black38),
                ),
              ),
              Expanded(
                child: InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: () {
                    Provider.of<StoryProvider>(context, listen: false)
                        .changePage(context);
                  },
                  child: Center(child: Container(color: Colors.black38)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, p, child) => WillPopScope(
        onWillPop: () async {
          final currentStoryIndex = p.curruntStory;
          if (currentStoryIndex != null) {
            disposeVideoController(currentStoryIndex);
          }
          p.clear();
          return true;
        },
        child: SafeArea(
          child: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: p.userPageController,
                    onPageChanged: (d) {
                      _videoControllers.keys
                          .toList()
                          .forEach(disposeVideoController);
                      p.updateCurruntUser(context, d);
                      p.update();
                    },
                    children: List.generate(
                      p.story.length,
                          (i) => Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                for (int j = 0;
                                j < (p.story[i].stories ?? []).length;
                                j++)
                                  Expanded(
                                    child: _buildStoryProgress(
                                      p.story[i].stories![j],
                                      j,
                                      i,
                                      p,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          // Header
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: SC.from_width(14),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  height: SC.from_width(36),
                                  width: SC.from_width(36),
                                  child: OnlineUserImageWidget(
                                    image: p.story[i].listener?.image ?? '',
                                    online: false,
                                    asset: false,
                                    hasStory: false,
                                  ),
                                ),
                                SizedBox(width: SC.from_width(10)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            p.story[i].listener?.name ?? '',
                                            style: Const.font_700_16(context),
                                          ),
                                          SizedBox(width: SC.from_width(5)),
                                          if (p.story[i].listener
                                              ?.userVerified ??
                                              false)
                                            Image.asset(
                                              "assets/icons/verIcon.png",
                                              width: SC.from_width(13),
                                            ),
                                        ],
                                      ),
                                      Text(
                                        DateTimeManager().formatTime12Hour(
                                          p.getCurruntStory()?.createdAt?.add(
                                              const Duration(minutes: 330)),
                                        ),
                                        style: Const.font_900_20(
                                          context,
                                          size: SC.from_width(10),
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Story content

                          Expanded(
                            child: PageView(
                              controller: p.storyPageController,
                              physics:
                              const NeverScrollableScrollPhysics(),
                              onPageChanged: (d) {
                                final currentStoryIndex = p.curruntStory;
                                if (currentStoryIndex != null) {
                                  disposeVideoController(currentStoryIndex);
                                }
                                p.updateCurruntStoryIndex(context, d);
                                p.update();
                              },
                              children: [
                                for (int j = 0;
                                j < (p.story[i].stories ?? []).length;
                                j++)
                                  _buildStoryWidget(
                                    story: p.story[i].stories![j],
                                    isVideo: p.story[i].stories![j].mediaType ==
                                        'VIDEO',
                                    storyIndex: j,
                                    context: context,
                                    isCurrentStory: p.curruntStory == j,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bottom bar
                Container(
                  height: SC.from_width(80),
                  color: Const.scaffoldColor,
                  padding: EdgeInsets.symmetric(
                    vertical: SC.from_width(20),
                    horizontal: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.self)
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (context) =>
                                      StoryViewBottomSheet(),
                                );
                              },
                              icon: Image.asset(
                                "assets/icons/eyeButtone.png",
                                width: SC.from_width(29),
                              ),
                            ),
                            Text("23", style: Const.font_400_16(context)),
                          ],
                        ),
                      if (!widget.self)
                        Expanded(
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                            children: [
                              SizedBox(width: SC.from_width(100)),
                              CirclButton(
                                active: p.story[p.curruntUserIndex].listener
                                    ?.setAvailability?.chat ??
                                    false,
                                onTap: () async {
                                  await Provider.of<ChatProvider>(
                                    context,
                                    listen: false,
                                  ).createThread(
                                    context,
                                    p.story[p.curruntUserIndex].listener?.id ??
                                        '',
                                  );
                                },
                                icon: Stack(
                                  children: [
                                    Positioned(
                                      bottom: SC.from_width(-.5),
                                      right: SC.from_width(-.5),
                                      child: Center(
                                        child: Image.asset(
                                          'assets/icons/onlinwidgetIcons/lets-icons_chat.png',
                                          width: SC.from_width(22),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              CirclButton(
                                active: p.story[p.curruntUserIndex].listener
                                    ?.setAvailability?.audioCall ??
                                    false,
                                onTap: () async {
                                  await Provider.of<AudioCallProvider>(
                                    context,
                                    listen: false,
                                  ).createThread(
                                    context,
                                    User.fromJson(
                                      p.story[p.curruntUserIndex].listener
                                          ?.toJson() ??
                                          {},
                                    ),
                                  );
                                },
                                icon: Center(
                                  child: Image.asset(
                                    'assets/icons/onlinwidgetIcons/mi_call (1).png',
                                    width: SC.from_width(22),
                                  ),
                                ),
                              ),
                              CirclButton(
                                active: p.story[p.curruntUserIndex].listener
                                    ?.setAvailability?.videoCall ??
                                    false,
                                onTap: () async {
                                  await Provider.of<VideoCallProvider>(
                                    context,
                                    listen: false,
                                  ).createThread(
                                    context,
                                    User.fromJson(
                                      p.story[p.curruntUserIndex].listener
                                          ?.toJson() ??
                                          {},
                                    ),
                                  );
                                },
                                icon: Center(
                                  child: Image.asset(
                                    'assets/icons/onlinwidgetIcons/tabler_video (1).png',
                                    width: SC.from_width(22),
                                  ),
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
      ),
    );
  }
}
