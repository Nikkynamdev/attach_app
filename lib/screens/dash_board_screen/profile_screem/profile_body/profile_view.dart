import 'package:attach/componant/custom_star_ratting.dart';
import 'package:attach/componant/profile_aVTAR.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/home_data_responce_model.dart';
import 'package:attach/modles/otp_responce.dart';
import 'package:attach/modles/usertype.dart';
import 'package:attach/myfile/myast%20dart%20file.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/providers/profileProvider.dart';
import 'package:attach/providers/selfStoryProvider.dart';
import 'package:attach/screens/storyView/self_story_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating/flutter_rating.dart';
import 'package:provider/provider.dart';

import '../../../home_sub_screen/listner_profile_detail_screen.dart';
import '../../../storyView/imageView.dart';

class ProfileView extends StatefulWidget {
  final Map? data;
  final User? listener;
  final String heroTag;
  const ProfileView({this.heroTag='',this.listener,this.data,super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {

  @override
  void initState() {
    super.initState();
    // Initialize story provider for this user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storyProvider = Provider.of<SelfStoryProvider>(context, listen: false);

      if (widget.listener?.id != null) {
        storyProvider.currentUserId = widget.listener!.id!;
        storyProvider.init();
        // You'll need to pass the socket instance here
        // For example: storyProvider.setSocket(socket, userId: widget.listener!.id!);
      }
    });
  }

  void _showProfileOptions(BuildContext context, SelfStoryProvider storyProvider) {
    final hasStory = widget.listener?.haveStory ?? false || storyProvider.story.isNotEmpty;
    final hasProfileImage = widget.listener?.image?.isNotEmpty == true;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              if (hasProfileImage)
                _buildOptionItem(
                  context,
                  icon: Icons.person,
                  title: 'View Profile Image',
                  onTap: () {
                    Navigator.pop(context);
                    _openProfileImageView(context);
                  },
                ),
              if (hasStory)
                _buildOptionItem(
                  context,
                  icon: Icons.auto_stories,
                  title: 'View Story',
                  onTap: () {
                    Navigator.pop(context);
                    _openStoryView(context, storyProvider);
                  },
                ),
              if (!hasStory && !hasProfileImage)
                _buildOptionItem(
                  context,
                  icon: Icons.info,
                  title: 'No content available',
                  onTap: () {
                    Navigator.pop(context);
                  },
                  isDisabled: true,
                ),
              SizedBox(height: 10),
              _buildOptionItem(
                context,
                icon: Icons.cancel,
                title: 'Cancel',
                onTap: () {
                  Navigator.pop(context);
                },
                textColor: Colors.red,
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
        Color? textColor,
        bool isDisabled = false,
      }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDisabled ? Colors.grey : (textColor ?? Colors.black),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDisabled ? Colors.grey : (textColor ?? Colors.black),
          fontSize: 16,
        ),
      ),
      onTap: isDisabled ? null : onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SelfStoryProvider>(
        builder: (context, storyProvider, child) {
          final hasStory = widget.listener?.haveStory ?? false || storyProvider.story.isNotEmpty;
          final hasProfileImage = widget.listener?.image?.isNotEmpty == true;
          final hasAnyContent = hasStory || hasProfileImage;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: widget.heroTag,
                child: GestureDetector(
                  onTap: () {
                    if(hasStory){
                      _showProfileOptions(context, storyProvider);
                    }else{
                      _openProfileImageView(context);
                    }
                  } ,
                  onLongPress: () {
                    if(hasStory){
                      _showProfileOptions(context, storyProvider);
                    }else{
                      _openProfileImageView(context);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasStory ? Const.yellow : null,
                    ),
                    child: Stack(
                      children: [
                        ProfileAvtar(
                          image: widget.listener?.image??'',
                          imageType: ImageType.network,
                          gender: widget.listener?.gender,
                          hasStory: hasStory,
                        ),
                        if (hasAnyContent)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.more_horiz,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: SC.from_width(18),),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.listener?.name??'',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Const.font_700_16(context,size: SC.from_width(20)),
                          ),
                        ),
                        SizedBox(width: SC.from_width(5),),
                        if(widget.listener?.userVerified??false)
                          Image.asset("assets/icons/verIcon.png",width: SC.from_width(14),),
                      ],
                    ),
                    SizedBox(height: SC.from_width(10),),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "${widget.listener?.count??0}",
                            style: Const.font_400_12(context,size: SC.from_width(16)),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "Rating",
                            style: Const.font_400_12(context,size: SC.from_width(14)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: SC.from_width(4),),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            "Followers",
                            style: Const.font_400_12(context,size: SC.from_width(14)),
                          ),
                        ),
                        Expanded(
                            flex: 2,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomStarRatting(
                                  ratting: (widget.listener?.rating??0).toInt(),
                                ),
                                SizedBox(width: SC.from_width(8),),
                                Text(
                                  "${widget.listener?.countOfRating??0}",
                                  style: Const.font_500_12(context,color: Color.fromRGBO(190, 190, 190, 1)),
                                )
                              ],
                            )
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          );
        }
    );
  }

  void _openStoryView(BuildContext context, SelfStoryProvider storyProvider) {
    if (storyProvider.story.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SelfStoryViewPage(comefrom: "user", userImage: widget.listener?.image, userName: widget.listener?.name,),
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

  void _openProfileImageView(BuildContext context) {
    if (widget.listener?.image?.isNotEmpty == true) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AdvancedImageViewerScreen(
            imageUrl: widget.listener!.image!,
            heroTag: widget.heroTag,
            imageTitle: widget.listener?.name,
          ),
        ),
      );
    } else {
      // Show error message if no profile image available
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No profile image available'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

class SelfProfileView extends StatefulWidget {
  final bool listner;
  const SelfProfileView({this.listner=true, super.key});

  @override
  State<SelfProfileView> createState() => _SelfProfileViewState();
}

class _SelfProfileViewState extends State<SelfProfileView> {

  void _showProfileOptions(BuildContext context, SelfStoryProvider storyProvider, ProfileProvider profileProvider) {
    final hasStory = storyProvider.story.isNotEmpty;
    final hasProfileImage = profileProvider.user?.image?.isNotEmpty == true;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),

              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              if (hasProfileImage)
                _buildOptionItem(
                  context,
                  icon: Icons.person,
                  title: 'View Profile Image',
                  onTap: () {
                    Navigator.pop(context);
                    _openSelfProfileImageView(context, profileProvider);
                  },
                ),
              if (hasStory)
                _buildOptionItem(
                  context,
                  icon: Icons.auto_stories,
                  title: 'View Story',
                  onTap: () {
                    Navigator.pop(context);
                    _openSelfStoryView(context, storyProvider);
                  },
                ),
              if (!hasStory && !hasProfileImage)
                _buildOptionItem(
                  context,
                  icon: Icons.info,
                  title: 'No content available',
                  onTap: () {
                    Navigator.pop(context);
                  },
                  isDisabled: true,
                ),
              SizedBox(height: 10),
              _buildOptionItem(
                context,
                icon: Icons.cancel,
                title: 'Cancel',
                onTap: () {
                  Navigator.pop(context);
                },
                textColor: Colors.red,
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
        Color? textColor,
        bool isDisabled = false,
      }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDisabled ? Colors.grey : (textColor ?? Colors.black),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDisabled ? Colors.grey : (textColor ?? Colors.black),
          fontSize: 16,
        ),
      ),
      onTap: isDisabled ? null : onTap,
    );
  }

  @override
  void initState() {
    super.initState();
    // Initialize story provider for current user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storyProvider = Provider.of<SelfStoryProvider>(context, listen: false);



      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      if (profileProvider.user?.id != null) {
        storyProvider.story.clear();
        storyProvider.currentUserId = profileProvider.user!.id!;
        storyProvider.init();
        // You'll need to pass the socket instance here
        // For example: storyProvider.setSocket(socket, userId: profileProvider.user!.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
        builder: (context, p, child) {
          return Consumer<SelfStoryProvider>(
              builder: (context, storyProvider, child) {
                final hasStory = storyProvider.story.isNotEmpty;
                final hasProfileImage = p.user?.image?.isNotEmpty == true;
                final hasAnyContent = hasStory || hasProfileImage;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: hasAnyContent ? () {
                        if(hasStory){
                          _openSelfStoryView(context, storyProvider);
                        }else{
                          _openSelfProfileImageView(context,  p);
                        }

                      } : null,
                      onLongPress: hasAnyContent ? () {

                        if(hasStory){
                          _openSelfStoryView(context, storyProvider);
                        }else{
                          _openSelfProfileImageView(context,  p);
                        }
                      } : null,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasStory ? Const.yellow : null,
                        ),
                        child: Stack(
                          children: [

                            ProfileAvtar(
                              image: p.user?.image??'',
                              imageType: ImageType.network,
                            ),

                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: SC.from_width(18),),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  "${p.user?.name??''}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Const.font_700_16(context,size: SC.from_width(20)),
                                ),
                              ),
                              SizedBox(width: SC.from_width(5),),
                              if(p.user?.userVerified==true)
                                Image.asset("assets/icons/verIcon.png",width: SC.from_width(14),),
                            ],
                          ),
                          SizedBox(height: SC.from_width(10),),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${p.user?.count??0}",
                                  style: Const.font_400_12(context,size: SC.from_width(16)),
                                ),
                              ),
                              if(p.user?.userType==UserType.listener)
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    "Rating",
                                    style: Const.font_400_12(context,size: SC.from_width(14)),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: SC.from_width(4),),
                          if(p.user?.userType==UserType.listener)...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    "Followers",
                                    style: Const.font_400_12(context,size: SC.from_width(14)),
                                  ),
                                ),
                                Expanded(
                                    flex: 2,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomStarRatting(
                                          ratting: (p.user?.rating??0).toInt(),
                                        ),
                                        SizedBox(width: SC.from_width(8),),
                                        Center(
                                          child: Text(
                                            "3.0 (2K+)",
                                            style: Const.font_500_12(context,color: Color.fromRGBO(190, 190, 190, 1)),
                                          ),
                                        )
                                      ],
                                    )
                                ),
                              ],
                            )
                          ] else...[
                            Text(
                              "Following",
                              style: Const.font_400_12(context,size: SC.from_width(14)),
                            ),
                          ],
                          // if(kDebugMode)
                          //   SelectableText(
                          //     p.user?.id??'',
                          //     style: Const.font_400_12(context,size: SC.from_width(14)),
                          //   ),
                        ],
                      ),
                    ),
                  ],
                );
              }
          );
        }
    );
  }

  void _openSelfStoryView(BuildContext context, SelfStoryProvider storyProvider) {
    if (storyProvider.story.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SelfStoryViewPage(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No stories available'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _openSelfProfileImageView(BuildContext context, ProfileProvider profileProvider) {
    if (profileProvider.user?.image?.isNotEmpty == true) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AdvancedImageViewerScreen(
            imageUrl: profileProvider.user!.image!,
            imageTitle: profileProvider.user?.name,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No profile image available'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}