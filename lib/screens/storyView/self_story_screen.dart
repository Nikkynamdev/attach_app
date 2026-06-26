import 'package:attach/api/local_db.dart';
import 'package:attach/componant/online_user_Image_widget.dart';
import 'package:attach/componant/storyProgress.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/home_data_responce_model.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/other/date_time_manager.dart';
import 'package:attach/providers/profileProvider.dart';
import 'package:attach/providers/selfStoryProvider.dart';
import 'package:attach/screens/home_sub_screen/story_view_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../componant/show_self_story_widget.dart';

class SelfStoryViewPage extends StatefulWidget {
  final String? comefrom;
  final String? userImage;
  final String? userName;

  const SelfStoryViewPage({super.key, this.comefrom, this.userImage, this.userName});

  @override
  State<SelfStoryViewPage> createState() => _SelfStoryViewPageState();
}

class _SelfStoryViewPageState extends State<SelfStoryViewPage> {
  int pad = 0;
  final PageController controller = PageController();

  bool _isVideoLode = false;
  Duration _duration = Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    Provider.of<SelfStoryProvider>(context, listen: false)
        .updatePageController(context, controller);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SelfStoryProvider>(
      builder: (context, p, child) => WillPopScope(
        onWillPop: () async {
          p.clear();
          return true;
        },
        child: SafeArea(
          child: Scaffold(
            body: Column(
              children: [
                // Progress bars
                Row(
                  children: [
                    for (int i = 0; i < p.story.length; i++)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                          child: i < p.storyIndex
                          // Previous stories = filled bar
                              ? Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          )
                              : (i == p.storyIndex &&
                              ((p.story[i].mediaType != "VIDEO") ||
                                  (p.story[i].mediaType == 'VIDEO' && _isVideoLode)))
                          // Current story = animated progress bar
                              ? StoryProgressBar(duration: _duration)
                          // Upcoming stories = grey bar
                              : Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade500,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: SC.from_width(10)),

                // Profile Row
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: SC.from_width(14)),
                  child: Row(
                    children: [
                      if (widget.comefrom == "user")
                        Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(shape: BoxShape.circle),
                          child: Image.network(
                            widget.userImage ?? '',
                            width: SC.from_width(40),
                            height: SC.from_width(40),
                          ),
                        ),
                      if (widget.comefrom != "user")
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          height: SC.from_width(36),
                          width: SC.from_width(36),
                          child: OnlineUserImageWidget(
                            image: DB.curruntUser?.image ?? '',
                            online: false,
                            asset: false,
                            hasStory: false,
                          ),
                        ),
                      SizedBox(width: SC.from_width(10)),
                      Expanded(
                        child: Consumer<ProfileProvider>(
                          builder: (context, prof, child) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  if (widget.comefrom == "user")
                                    Text(widget.userName ?? '',
                                        style: Const.font_700_16(context)),
                                  if (widget.comefrom != "user")
                                    Text('My Story', style: Const.font_700_16(context)),
                                  SizedBox(width: SC.from_width(5)),
                                  if (prof.user?.userVerified == true)
                                    Image.asset(
                                      "assets/icons/verIcon.png",
                                      width: SC.from_width(13),
                                    ),
                                ],
                              ),
                              Text(
                                DateTimeManager()
                                    .formatTime12Hour(p.story[pad].createdAt) ??
                                    '',
                                style: Const.font_900_20(context,
                                    size: SC.from_width(10), color: Colors.grey),
                              )
                            ],
                          ),
                        ),
                      ),
                      if (widget.comefrom != "user")
                        PopupMenuButton(
                          color: Colors.white,
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              onTap: () {
                                Provider.of<SelfStoryProvider>(context, listen: false)
                                    .deleteStory(context, p.story[pad].id ?? '');
                              },
                              height: SC.from_width(10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: SC.from_width(5)),
                                  Text(
                                    "Remove",
                                    style: Const.font_400_12(context,
                                        color: Colors.black,
                                        size: SC.from_width(14)),
                                  )
                                ],
                              ),
                            )
                          ],
                        )
                    ],
                  ),
                ),
                SizedBox(height: SC.from_width(10)),

                // Story PageView
                Expanded(
                  child: PageView(
                    controller: controller,
                    onPageChanged: (d) {
                      _duration = Duration(seconds: 10);
                      _isVideoLode = false;
                      pad = d;
                      p.updateIndex(d);
                      p.resatTimer(context);
                      setState(() {});
                    },
                    children: [
                      for (SelfStoryModel s in p.story)
                        ShowStoryWidgetForSelf(
                          key: ValueKey(s.id),
                          story: s,
                          isVideo: s.mediaType == "VIDEO",
                          onVideoStart: (d) {
                            _duration = d;
                            _isVideoLode = true;
                            setState(() {});
                          },
                        )
                    ],
                  ),
                ),

                if (widget.comefrom != "user")
                  Container(
                    height: SC.from_width(80),
                    color: Const.scaffoldColor,
                    padding: EdgeInsets.symmetric(
                        vertical: SC.from_width(20), horizontal: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: () async {
                            if ((p.story[pad].seenCount ?? 0) > 0) {
                              p.stopTimer();
                              await showModalBottomSheet(
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (context) => StoryViewBottomSheet(i: pad),
                              );
                              p.startAgainTimer(context);
                            }
                          },
                          icon: Image.asset(
                            "assets/icons/eyeButtone.png",
                            width: SC.from_width(29),
                          ),
                        ),
                        Text("${p.story[pad].seenCount}",
                            style: Const.font_400_16(context)),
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
