import 'package:attach/componant/online_user_Image_widget.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/chat_contect_model.dart' hide Story;
import 'package:attach/modles/home_data_responce_model.dart'
    hide Listener, Story;
import 'package:attach/myfile/myast%20dart%20file.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/other/date_time_manager.dart';
import 'package:attach/providers/chatProvider.dart';
import 'package:attach/providers/my_hleper.dart';
import 'package:attach/providers/profileProvider.dart';
import 'package:attach/screens/dash_board_screen/inbox/chat_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Listener;
import 'package:provider/provider.dart';

import '../providers/story_provider.dart';
import '../screens/storyView/simpleStroyPage.dart';
import '../screens/storyView/view_page.dart';

class ChatPageListTile extends StatefulWidget {
  final Map? data;
  final ChatContact? contact;

  const ChatPageListTile({this.contact, this.data, super.key});

  @override
  State<ChatPageListTile> createState() => _ChatPageListTileState();
}

class _ChatPageListTileState extends State<ChatPageListTile> {
  @override
  Widget build(BuildContext context) {
    print("===================================================");
    print(widget.contact?.storyArray);
    return InkWell(
      onLongPress:
          (kReleaseMode)
              ? null
              : () {
                MyHelper.serverError(context, "${widget.contact?.toJson()}");
              },
      onTap: () {
        Provider.of<ChatProvider>(
          context,
          listen: false,
        ).startChat(widget.contact?.id ?? '');
        RoutTo(
          context,
          child: (p0, p1) => ChatScreen(contactId: widget.contact?.id ?? ''),
        );
      },

      child: Container(
        height: SC.from_width(80),
        margin: const EdgeInsets.only(left: 14, right: 14),
        child: Row(
          children: [
            Hero(
              tag:
                  'chat_page${widget.contact?.user?.id}${widget.contact?.user?.image ?? ''}',
              child: InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: () {
                  if (Provider.of<ProfileProvider>(
                        context,
                        listen: false,
                      ).user?.userType !=
                      "LISTENER") {
                    if (widget.contact?.listenerId?.storyArray?.isNotEmpty ??
                        false) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => SimpleStoryViewPage(
                                listener: Listener(
                                  id: widget.contact?.listenerId?.id ?? '',
                                  name: widget.contact?.listenerId?.name ?? '',
                                  image:
                                      widget.contact?.listenerId?.image ?? '',
                                  userVerified:
                                      widget
                                          .contact
                                          ?.listenerId
                                          ?.userVerified ??
                                      false,
                                ),
                                stories:
                                    widget.contact?.listenerId?.storyArray
                                        ?.map(
                                          (story) => Story(
                                            id: story.id!,
                                            mediaUrl: story.imageOrVideo ?? "",
                                            mediaType:
                                                story.mediaType ?? 'IMAGE',
                                            createdAt: story.createdAt,
                                            seen: story.seen ?? false,
                                          ),
                                        )
                                        .toList() ??
                                    [],
                                isSelf:
                                    false, // Set to true if it's the current user's own stories
                              ),
                        ),
                      );
                    }
                  }
                },
                child: OnlineUserImageWidget(
                  online: widget.contact?.user?.online ?? false,
                  busy: widget.contact?.user?.isBusy ?? false,
                  image: widget.contact?.user?.image ?? '',
                  hasStory:
                      Provider.of<ProfileProvider>(
                                context,
                                listen: false,
                              ).user?.userType ==
                              "LISTENER"
                          ? false
                          : widget
                                  .contact
                                  ?.listenerId
                                  ?.storyArray
                                  ?.isNotEmpty ??
                              false,
                ),
              ),
            ),
            SizedBox(width: SC.from_width(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          widget.contact?.user?.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Const.font_900_20(
                            context,
                            size: SC.from_width(16),
                          ),
                        ),
                      ),
                      SizedBox(width: SC.from_width(8)),
                      if (widget.contact?.user?.userVerified ?? false)
                        Image.asset(
                          "assets/icons/verIcon.png",
                          width: SC.from_width(18),
                        ),
                    ],
                  ),
                  Text(
                    widget.contact?.lastMessage?.message ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Const.font_400_12(
                      context,
                      color: const Color.fromRGBO(190, 190, 190, 1),
                    )?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateTimeManager().formatTime12Hour(
                        widget.contact?.lastMessage?.createdAt?.add(
                          const Duration(minutes: 330),
                        ),
                      ) ??
                      '',
                  style: Const.font_400_14(
                    context,
                    size: SC.from_width(10),
                    color: const Color.fromRGBO(190, 190, 190, 1),
                  ),
                ),
                SizedBox(height: SC.from_width(13)),
                if ((widget.contact?.unseenCount ?? 0) > 0)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: SC.from_width(8)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '${widget.contact?.unseenCount ?? ''}',
                      style: Const.font_700_16(
                        context,
                        size: SC.from_width(10),
                        color: Colors.black,
                      ),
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
