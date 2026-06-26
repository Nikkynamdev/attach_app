import 'package:attach/api/local_db.dart';
import 'package:attach/componant/chat_bubble.dart';
import 'package:attach/componant/online_user_Image_widget.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/otp_responce.dart';
import 'package:attach/modles/usertype.dart';
import 'package:attach/myfile/myast%20dart%20file.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/noticiation/notificationService.dart';
import 'package:attach/other/date_time_manager.dart';
import 'package:attach/providers/audio%20call%20provider.dart';
import 'package:attach/providers/chatProvider.dart';
import 'package:attach/providers/chat_screen_message_field.dart';
import 'package:attach/providers/videoCallProvider.dart';
import 'package:attach/screens/home_sub_screen/listner_profile_detail_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import '../../../providers/profileProvider.dart';
import '../../../providers/selfStoryProvider.dart';
import '../../storyView/self_story_screen.dart';

class ChatScreen extends StatefulWidget {
  final String? contactId;

  const ChatScreen({this.contactId, Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      final storyProvider = Provider.of<SelfStoryProvider>(
        context,
        listen: false,
      );

      chatProvider.setOnChatScreen(true);

      // Ensure thread is started with contactId
      if (widget.contactId != null && chatProvider.threadId == null) {
        await chatProvider.createThread(context, widget.contactId!);
      } else if (widget.contactId != null) {
        await chatProvider.startChat(widget.contactId!);
      }

      // Wait for user data to be loaded
      if (chatProvider.user == null) {
        // Listen for provider updates until user is set
        bool userLoaded = false;
        void listener() {
          if (chatProvider.user != null) {
            userLoaded = true;
            storyProvider.currentUserId = chatProvider.user!.id!;
            storyProvider.init();
            chatProvider.removeListener(
              listener,
            ); // Remove listener to avoid memory leaks
            setState(() {}); // Update UI if needed
          }
        }

        chatProvider.addListener(listener);

        // Fallback: Timeout after 5 seconds to avoid infinite waiting
        await Future.any([
          Future.delayed(const Duration(seconds: 5)),
          Future.doWhile(() async {
            await Future.delayed(const Duration(milliseconds: 100));
            return !userLoaded;
          }),
        ]);

        if (!userLoaded) {
          Logger().e("User data not loaded for contactId: ${widget.contactId}");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to load user data'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        // User is already loaded
        storyProvider.currentUserId = chatProvider.user!.id!;
        storyProvider.init();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    var p = Provider.of<ChatProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    p.setOnChatScreen(false);

    Provider.of<ProfileProvider>(context, listen: false).getUser(context);

    //dispose story provider
    var storyProvider = Provider.of<SelfStoryProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    storyProvider.story.clear();
    storyProvider.dispose();
  }

  bool _canTap = true;
  bool _isLoading = false;

  void _openStoryView(
    BuildContext context,
    SelfStoryProvider storyProvider,
    String userImage,
    String userName,
  ) {
    if (storyProvider.story.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => SelfStoryViewPage(
                comefrom: "user",
                userImage: userImage,
                userName: userName,
              ),
        ),
      );
    } else {
      // Show error message if no stories available
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No stories available'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, p, child) {
        return WillPopScope(
          onWillPop: () async {
            p.setOnChatScreen(false);
            p.cleaProvider();
            p.stopChat();
            return true;
          },
          child: Scaffold(
            appBar: AppBar(
              leadingWidth: SC.from_width(85),
              titleSpacing: 0,

              leading: Container(
                margin: EdgeInsets.only(left: 5),
                child: InkWell(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(100),
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(Icons.arrow_back),
                        ),
                        SizedBox(width: SC.from_width(10)),
                        InkWell(
                          onTap: () {
                            if (p.user?.id != null) {
                              RoutTo(
                                context,
                                child:
                                    (p0, p1) => ListenerProfileDetailScreen(
                                      id: p.user!.id!,
                                      cameFromChat: true,
                                    ),
                              );
                            }
                          },
                          child: Consumer<SelfStoryProvider>(
                            builder: (context, storyProvider, child) {
                              return InkWell(
                                onTap: () {
                                  if (storyProvider.story.isNotEmpty) {
                                    _openStoryView(
                                      context,
                                      storyProvider,
                                      p.user?.image ?? '',
                                      p.user?.name ?? '',
                                    );
                                  }
                                },
                                child: SizedBox(
                                  height: SC.from_width(40),
                                  width: SC.from_width(40),
                                  child: OnlineUserImageWidget(
                                    online: false,
                                    image: p.user?.image ?? '',
                                    hasStory: storyProvider.story.isNotEmpty,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              title: InkWell(
                onTap: () {
                  if (p.user?.id != null) {
                    RoutTo(
                      context,
                      child:
                          (p0, p1) => ListenerProfileDetailScreen(
                            id: p.user!.id!,
                            cameFromChat: true,
                          ),
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(width: SC.from_width(10)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    p.user?.name ?? '',
                                    style: Const.font_500_16(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: SC.from_width(5)),
                                if (p.user?.userVerified ?? false)
                                  Image.asset(
                                    "assets/icons/verIcon.png",
                                    width: SC.from_width(18),
                                  ),
                              ],
                            ),
                            //Text(p.user!.lastSeen.toString()),
                            Text(
                              // p.user!.online.toString(),
                              (p.user?.online ?? false)
                                  ? 'Online'
                                  : "Last seen${DateTimeManager().formatTime12Hour(p.user?.lastSeen?.add(Duration(hours: 5, minutes: 30)))}",
                              style: Const.font_400_12(
                                context,
                                size: SC.from_width(10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                // Text("${DB.curruntUser?.userType}"),
                // Text("${UserType.user}"),
                // Text(kDebugMode.toString()),
                //if ((DB.curruntUser?.userType == UserType.user || kDebugMode))
                if ((DB.curruntUser?.userType == UserType.user))
                  Consumer<VideoCallProvider>(
                    builder:
                        (context, videoCall, child) => IconButton(
                          onPressed: () async {
                            if (_canTap == false) {
                              return;
                            } else {
                              _canTap = false;
                              var u = User.fromJson(p.user!.toJson());

                              Logger().i(u.toJson());

                              await videoCall.makeVideoCall(
                                context,
                                threadId: p.threadId ?? '',
                                user: u,
                              );
                              _canTap = true;
                            }
                          },
                          icon: Image.asset(
                            "assets/icons/inboxpageicons/vid.png",
                            width: SC.from_width(30),
                          ),
                        ),
                  ),

                SizedBox(width: SC.from_width(10)),

                // if ((DB.curruntUser?.userType == UserType.user || kDebugMode))
                if ((DB.curruntUser?.userType == UserType.user))
                  Consumer<AudioCallProvider>(
                    builder:
                        (context, audionCall, child) => IconButton(
                          onPressed: () async {
                            if (_canTap == false) {
                              return;
                            } else {
                              _canTap = false;
                              await audionCall.makeAudioCall(
                                context,
                                user: User.fromJson(p.user!.toJson()),
                                threadId: p.threadId ?? '',
                              );
                              _canTap = true;
                            }
                          },
                          color: Const.yellow,
                          icon: Image.asset(
                            "assets/icons/inboxpageicons/aud.png",
                            width: SC.from_width(25),
                          ),
                        ),
                  ),

                SizedBox(width: SC.from_width(5)),
              ],
            ),

            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child:
                          (p.loading)
                              ? Center(child: CircularProgressIndicator())
                              : ListView(
                                reverse: p.message.isNotEmpty,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 20,
                                ),
                                children: [
                                  if (p.userIsTyping) ChatBubble(typing: true),

                                  if (p.message.isNotEmpty)
                                    for (var m in p.message)
                                      ChatBubble(
                                        key: ValueKey(m.id),
                                        message: m,
                                      ),
                                  if (p.message.isEmpty)
                                    _SafeConversationCard(),
                                ],
                              ),
                    ),

                    //
                    Hero(tag: "messageTag", child: ChatScreenMessageField()),
                  ],
                ),

                //
                if (DB.curruntUser?.userType == UserType.user &&
                    p.sessionId != "" &&
                    p.sessionId != null)
                  Positioned(
                    top: 10,
                    right: 14,
                    child: InkWell(
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                      onTap: () async {
                        if (_canTap && !_isLoading) {
                          setState(() => _isLoading = true);
                          _canTap = false;

                          await p.endSession(context);

                          _canTap = true;
                          setState(() => _isLoading = false);
                        }
                      },

                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black,
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Row(
                            children: [
                              _isLoading
                                  ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Icon(
                                    Icons.stop_rounded,
                                    color: Colors.white,
                                  ),
                              SizedBox(width: 5),
                              Text(
                                "Stop Session",
                                style: Const.font_400_12(context),
                              ),
                              SizedBox(width: 2),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SafeConversationCard extends StatelessWidget {
  const _SafeConversationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(top: 30),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(SC.from_width(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shield,
                  color: Colors.green,
                  size: SC.from_width(24),
                ),
                SizedBox(width: SC.from_width(8)),
                Expanded(
                  child: Text(
                    '100% Safe & Private Conversation',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'ProductSans',
                      fontSize: SC.from_width(17),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: SC.from_width(12)),
            // Info Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.warning_amber_rounded,
                    iconColor: Colors.red,
                    text: 'Do not share\nany sensitive\ninformation',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.forum,
                    iconColor: Colors.blue,
                    text: 'Conversation are\nnot shared with\nanyone',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.lock,
                    iconColor: Colors.orange,
                    text: 'Conversation are\nencrypted &\nsecure',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _InfoItem({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 40),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.all(3),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Const.font_400_12(context),
          ),
        ),
      ],
    );
  }
}
