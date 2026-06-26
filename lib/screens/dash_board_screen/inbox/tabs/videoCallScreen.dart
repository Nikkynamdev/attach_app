import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:attach/api/local_db.dart';
import 'package:attach/modles/otp_responce.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/noticiation/notificationService.dart';
import 'package:attach/providers/videoCallProvider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VideoCallScreen extends StatefulWidget {
  final String channelId;
  final String callId;
  final User user;

  const VideoCallScreen({
    required this.user,
    required this.callId,
    required this.channelId,
    super.key,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  Offset _localVideoPosition = Offset.zero;
  double _localVideoWidth = 120;
  double _localVideoHeight = 160;
  bool _isLocalVideoMinimized = false;

  @override
  void initState() {
    super.initState();
    _setInitialLocalVideoPosition();

    final provider = Provider.of<VideoCallProvider>(context, listen: false);
    provider.closeOverlay();
    provider.closetimer();
    provider.getPermmission();
    provider.setChanel(widget.channelId, widget.callId, widget.user);
    provider.onCall(true);
    provider.startVideoCall();
    DB().deleteCallEvent();
  }

  void _setInitialLocalVideoPosition() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final screenWidth = MediaQuery.of(context).size.width;
      setState(() {
        _localVideoPosition = Offset(
          screenWidth - _localVideoWidth - 16, // 16px from right edge
          80, // 80px from top (below status bar)
        );
      });
    });
  }

  void _toggleLocalVideoSize() {
    setState(() {
      if (_isLocalVideoMinimized) {
        // Restore to normal size
        _localVideoWidth = 120;
        _localVideoHeight = 160;
      } else {
        // Minimize to smaller size
        _localVideoWidth = 80;
        _localVideoHeight = 120;
      }
      _isLocalVideoMinimized = !_isLocalVideoMinimized;
      _repositionLocalVideo();
    });
  }

  void _repositionLocalVideo() {
    final screenWidth = MediaQuery.of(context).size.width;
    setState(() {
      _localVideoPosition = Offset(screenWidth - _localVideoWidth - 16, 80);
    });
  }

  @override
  void dispose() {
    super.dispose();
    final provider = Provider.of<VideoCallProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    provider.onCall(false);
  }

  bool canTap = true;

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoCallProvider>(
      builder:
          (context, p, child) => WillPopScope(
            onWillPop: () async {
              if (p.isLocalUserJoined) {
                p.showOverlay(context);
              }
              p.onCall(false);
              return true;
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              body: Stack(
                children: [
                  // Fullscreen remote video
                  Positioned.fill(
                    child:
                        p.remoteUid != null
                            ? AgoraVideoView(
                              controller: VideoViewController.remote(
                                rtcEngine: p.engine!,
                                canvas: VideoCanvas(uid: p.remoteUid),
                                connection: RtcConnection(
                                  channelId: widget.channelId,
                                ),
                              ),
                            )
                            : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Text("sssssssssss"),
                                  CircleAvatar(
                                    radius: 50,
                                    backgroundImage: NetworkImage(
                                      widget.user.image ?? '',
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Calling ${widget.user.name}...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Waiting for user to join',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                  ),

                  // Top bar
                  Padding(
                    padding: const EdgeInsets.only(top: 58.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${p.user?.name ?? ''}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: 4),
                            if (p.remoteUid != null) ...[
                              CallTimer(),
                            ] else ...[
                              Text(
                                "Connecting...",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Bottom buttons
                  Padding(
                    padding: const EdgeInsets.only(bottom: 38.0),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          GestureDetector(
                            onTap: () => p.toggleSpeaker(),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.black.withOpacity(.3),
                              child: Icon(
                                p.isSpeakerOn
                                    ? Icons.volume_up
                                    : Icons.volume_off,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () => p.toggleMic(),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.black.withOpacity(.3),
                              child: Icon(
                                p.isMicMuted ? Icons.mic_off : Icons.mic,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () async {
                              if (canTap) {
                                canTap = false;
                                await p.leaveCall(update: true);
                                p.onCall(false);
                                Navigator.pop(context);
                                canTap = true;
                              }
                            },
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.call_end,
                                color: Colors.white,
                                size: SC.from_width(30),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Local user video (positioned like WhatsApp - top right corner)
                  if (p.isLocalUserJoined)
                    Positioned(
                      left: _localVideoPosition.dx,
                      top: _localVideoPosition.dy,
                      child: SafeArea(
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _localVideoPosition += details.delta;

                              // Keep the video within screen bounds
                              final screenWidth =
                                  MediaQuery.of(context).size.width;
                              final screenHeight =
                                  MediaQuery.of(context).size.height;

                              // Minimum distance from edges
                              final minDistance = 8.0;

                              if (_localVideoPosition.dx < minDistance) {
                                _localVideoPosition = Offset(
                                  minDistance,
                                  _localVideoPosition.dy,
                                );
                              }
                              if (_localVideoPosition.dx >
                                  screenWidth -
                                      _localVideoWidth -
                                      minDistance) {
                                _localVideoPosition = Offset(
                                  screenWidth - _localVideoWidth - minDistance,
                                  _localVideoPosition.dy,
                                );
                              }
                              if (_localVideoPosition.dy < minDistance) {
                                _localVideoPosition = Offset(
                                  _localVideoPosition.dx,
                                  minDistance,
                                );
                              }
                              if (_localVideoPosition.dy >
                                  screenHeight -
                                      _localVideoHeight -
                                      SC.from_width(80) -
                                      minDistance) {
                                _localVideoPosition = Offset(
                                  _localVideoPosition.dx,
                                  screenHeight -
                                      _localVideoHeight -
                                      SC.from_width(80) -
                                      minDistance,
                                );
                              }
                            });
                          },
                          onDoubleTap: _toggleLocalVideoSize,
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            width: _localVideoWidth,
                            height: _localVideoHeight,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                  children: [
                                    AgoraVideoView(
                                      controller: VideoViewController(
                                        rtcEngine: p.engine!,
                                        canvas: VideoCanvas(uid: 0),
                                      ),
                                    ),
                                    // Camera switch button
                                    Positioned(
                                      bottom: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () => p.switchCamera(),
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(.5),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.cameraswitch_sharp,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Minimize/Maximize button
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: _toggleLocalVideoSize,
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(.5),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _isLocalVideoMinimized
                                                ? Icons.zoom_in_map
                                                : Icons.zoom_out_map,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
    );
  }
}

class CallTimer extends StatefulWidget {
  const CallTimer({super.key});

  @override
  State<CallTimer> createState() => _CallTimerState();
}

class _CallTimerState extends State<CallTimer> {
  int timeInSeconds = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        timeInSeconds++;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String get formattedTime {
    final minutes = timeInSeconds ~/ 60;
    final seconds = timeInSeconds % 60;
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');
    return "$minutesStr:$secondsStr";
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formattedTime,
      style: const TextStyle(color: Colors.white70, fontSize: 14),
    );
  }
}
