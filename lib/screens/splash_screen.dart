import 'package:attach/bd/bd_call_event_handler.dart';
import 'package:attach/api/local_db.dart';
import 'package:attach/callScreens/AudioCallScreen.dart';
import 'package:attach/modles/custom_calls_info.dart';
import 'package:attach/screens/dash_board_screen/inbox/tabs/videoCallScreen.dart';
import 'package:attach/providers/profileProvider.dart';
import 'package:attach/providers/videoCallProvider.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  final ReceivedAction? action;
  const SplashScreen({this.action, super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    /// IMPORTANT:
    /// Don’t run async / Provider / navigation inside initState directly.
    /// Delay to next frame so GetMaterialApp + Providers are ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      start();
    });
  }

  Future<void> start() async {

    /// PRINT NOTIFICATION ACTION VALUE
    if (widget.action == null) {
      print("action null h ab kya kere");
    } else {
      print("action null nai h to kya karna h");
    }

    /// SAFE LISTENER INIT
    await addBGListener();

    /// CHECK SAVED CALL EVENTS (CallKit incoming)
    final pendingCall = await DB().getCallEvent();

    if (!mounted) return;

    if (pendingCall != null) {
      print("Found pending call: ${pendingCall.eventName}");

      if (pendingCall.eventName == CustomCallEventName.videoCallPicked) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => VideoCallScreen(
              user: pendingCall.user!,
              callId: pendingCall.callId!,
              channelId: pendingCall.threadId ?? '',
            ),
          ),
        );
        return;
      }

      if (pendingCall.eventName == CustomCallEventName.audioCallPicked) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => AudioCallScreen(
              user: pendingCall.user!,
              callId: pendingCall.callId!,
              threadId: pendingCall.threadId ?? '',
            ),
          ),
        );
        return;
      }
    }

    /// PERMISSIONS
    await requestAppPermissions();

    /// LOGIN CHECK (Provider safe now)
    Provider.of<ProfileProvider>(context, listen: false)
        .checkUserLogIn(context, widget.action);

    /// VIDEO CALL PROVIDER PERMISSIONS
    final videoProvider =
    Provider.of<VideoCallProvider>(context, listen: false);

    /// Again delay to avoid context issues
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await videoProvider.getPermmission();
    });
  }

  /// APP PERMISSIONS
  Future<void> requestAppPermissions() async {
    var mic = await Permission.microphone.request();
    var btConnect = await Permission.bluetoothConnect.request();
    var btScan = await Permission.bluetoothScan.request();

    print("Permission status:\n"
        "microphone = $mic\n"
        "bluetoothConnect = $btConnect\n"
        "bluetoothScan = $btScan");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Image.asset("assets/icons/attachLancharIcon.png"),
        ),
      ),
    );
  }
}
