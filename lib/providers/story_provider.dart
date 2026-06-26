import 'dart:async';
import 'package:attach/modles/home_data_responce_model.dart';
import 'package:attach/providers/my_hleper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

class StoryProvider with ChangeNotifier
{
  //this is for my user
  final bool _activeTimer = (kDebugMode)?true:false;

  List<StoryModel> _story = [];
  List<Story> _storyArray = [];
  final int _userPosition= 0;
  Timer?_timer;
  int _totalUserStory =0;
  int _curruntUserIndex = 0;
  int _currunStory = 0;
  bool _isDispose = false;
  int _currntUserStoryLength =0;
  PageController _userController = PageController();
  PageController _storyController = PageController();
  final TextEditingController _commentController = TextEditingController();
  Duration _timerDuration =  Duration(seconds: 10);

  // Video controller management
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  List<StoryModel> get story =>_story;
  PageController get userPageController =>_userController;
  PageController get storyPageController =>_storyController;
  int get  curruntStory =>_currunStory;
  int get curruntUserIndex =>_curruntUserIndex;
  TextEditingController get commentController =>_commentController;
  Duration get timerDuration =>_timerDuration;
  bool get isDispose =>_isDispose;
  VideoPlayerController? get videoController => _videoController;
  bool get isVideoInitialized => _isVideoInitialized;
  List<Story> get storyArray =>_storyArray;

  setStory(List<StoryModel> data)
  {
    _story = data;
    _totalUserStory = _story.length;
    notifyListeners();
  }

  Story? getCurruntStory()
  {
    return _story[_curruntUserIndex].stories?[_currunStory];
  }

  logout()
  {
    clear();
    _story = [];
  }

  clear()
  {
    _timer?.cancel();
    _curruntUserIndex = 0;
    _currunStory = 0;
    _commentController.clear();
    _disposeVideoController();
  }

  // Video controller methods
  void initializeVideoController(String videoUrl) async {
    _disposeVideoController();

    _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

    try {
      await _videoController!.initialize();
      _isVideoInitialized = true;
      notifyListeners();
    } catch (e) {
      print('Error initializing video controller: $e');
      _isVideoInitialized = false;
      _disposeVideoController();
    }
  }

  void setStoryArray(List<Story>? data)
  {
    _storyArray = data!;
    notifyListeners();
  }

  void playVideo() {
    if (_videoController != null && _isVideoInitialized) {
      _videoController!.play();
    }
  }

  void pauseVideo() {
    if (_videoController != null && _videoController!.value.isPlaying) {
      _videoController!.pause();
    }
  }

  void _disposeVideoController() {
    _videoController?.dispose();
    _videoController = null;
    _isVideoInitialized = false;
  }

  Duration? getVideoDuration() {
    return _videoController?.value.duration;
  }

  bool isVideoPlaying() {
    return _videoController?.value.isPlaying ?? false;
  }

  setUser(BuildContext context,{
    required int curruntUserIndex,
  })
  {
    print("this is set user");

    _userController.dispose();
    _storyController.dispose();
    _disposeVideoController();

    _userController = PageController(initialPage: curruntUserIndex);
    _curruntUserIndex = curruntUserIndex;
    _storyController = PageController();
    _currntUserStoryLength =  _story[curruntUserIndex].stories?.length??0;
    _currunStory = 0;

    if(_activeTimer)
    {
      _timer = Timer(Duration(seconds: 10), (){
        changePage(context);
      });
    }
    print("this is set user");
  }

  resetTime(BuildContext context,{Duration? duration})
  {
    _timer?.cancel();
    if(_activeTimer)
    {
      _timer = Timer(duration??Duration(seconds: 10), (){
        changePage(context);
      });
    }
    _commentController.clear();
  }

  setPage(int i)
  {
    _userController.jumpTo(i.toDouble());
  }

  updateCurruntUser(BuildContext context,int i)
  {
    _curruntUserIndex = i;
    _currntUserStoryLength  = _story[_curruntUserIndex].stories!.length;
    _storyController.jumpTo(0);
    _currunStory = 0;
    _disposeVideoController();
    resetTime(context);
  }

  updateCurruntStoryIndex(BuildContext context,int i)
  {
    _currunStory = i;
    print("this is currunt story $_currunStory");
    _disposeVideoController();
    resetTime(context);
  }

  previousPage()
  {
    if(curruntStory>0)
    {
      _storyController.previousPage(duration:Duration(milliseconds: 300), curve: Curves.linear);
    }
    else if(curruntStory==0&&_curruntUserIndex>0)
    {
      _userController.previousPage(duration:Duration(milliseconds: 300), curve: Curves.linear);
    }
  }

  changePage(BuildContext context)
  {
    print(_currunStory<_currntUserStoryLength-1);

    if(_currunStory<_currntUserStoryLength-1)
    {
      _storyController.nextPage(duration:Duration(milliseconds: 300), curve: Curves.linear);
    }
    else if(_curruntUserIndex<_totalUserStory-1)
    {
      _userController.nextPage(duration:Duration(milliseconds: 300), curve: Curves.linear);
    }
    else
    {
      Navigator.pop(context);
    }

    print("currunt User  = $_curruntUserIndex\n total user = $_totalUserStory \n currntSoty = $_currunStory \n total Story of user = ${_currntUserStoryLength}");
  }

  update()=>notifyListeners();

  @override
  void dispose() {
    _timer?.cancel();
    _userController.dispose();
    _storyController.dispose();
    _commentController.dispose();
    _disposeVideoController();
    _isDispose = true;
    super.dispose();
  }
}