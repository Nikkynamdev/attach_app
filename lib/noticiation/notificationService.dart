import 'dart:convert';
import 'dart:io';
import 'package:attach/noticiation/notification%20action%20handler.dart';
import 'package:attach/noticiation/notificationservice/call_kit_action_handler.dart';
import 'package:attach/noticiation/notificationservice/handel_audio_call.dart';
import 'package:attach/noticiation/notificationservice/handle_video_call.dart';
import 'package:attach/providers/my_hleper.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:logger/logger.dart';
import 'package:attach/providers/call_kit_mennager.dart';
import 'package:attach/modles/otp_responce.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  // // Future<bool> getNotificationPermission() async {
  // //   print("[1] Starting permission check");
  // //
  // //   try {
  // //     final alreadyGranted =
  // //         await AwesomeNotifications().isNotificationAllowed();
  // //     if (alreadyGranted) {
  // //       print("[2] Permissions already granted");
  // //       return true;
  // //     }
  // //
  // //     print("[3] Requesting permissions");
  // //
  // //     final permissionRequest = AwesomeNotifications()
  // //         .requestPermissionToSendNotifications(
  // //           permissions: [
  // //             NotificationPermission.Vibration,
  // //             NotificationPermission.Sound,
  // //             NotificationPermission.Alert,
  // //             NotificationPermission.Badge,
  // //             if (Platform.isIOS) NotificationPermission.CriticalAlert,
  // //             if (Platform.isAndroid) NotificationPermission.FullScreenIntent,
  // //           ],
  // //         )
  // //         .timeout(
  // //           const Duration(seconds: 10),
  // //           onTimeout: () {
  // //             print("[4] Permission request timed out");
  // //             return false;
  // //           },
  // //         );
  // //
  // //     final result = await permissionRequest;
  // //     print("[5] Permission result: $result");
  // //     return result;
  // //   } catch (e) {
  // //     print("[6] Permission error: $e");
  // //     return false;
  // //   }
  // // }
  //
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // Initialize Firebase Messaging
  Future<void> initialize(BuildContext context) async {
    // Request notification permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );

    // Check authorization status
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else {
      print('User declined or has not accepted permission');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Logger().i("notification recived ${message.toMap()}");

      showNotification(message);
    });

  }

  Future<String?> getToken() async {
    if (kDebugMode) {
      var d = await FirebaseMessaging.instance.getToken();
      return d;
    } else {
      try {
        NotificationSettings settings =
            await FirebaseMessaging.instance.requestPermission();

        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          String? token = await FirebaseMessaging.instance.getToken();
          print('FCM Token: $token');
          return token;
        }
      } catch (e) {
        print('Error getting FCM token: $e');
        MyHelper.snakeBar(
          navigatorKey.currentContext!,
          title: 'Failed to get FCM token',
          message:
              "Please Check Your Internet Connection or Update Your Google Play Services",
          type: SnakeBarType.error,
        );
      }
    }
  }

  startListen() {
    FirebaseMessaging.onMessage.listen((message) {
      Logger().i("notification recived ${message.toMap()}");

      showNotification(message);
    });
  }

  initChannel() async {
    Logger().i("initing notification channesl");

    await AwesomeNotifications().initialize(
      null, //'resource://drawable/res_app_icon',//
      [
        NotificationChannel(
          channelKey: 'NOTIFICATION_CHANNEL',
          channelName: 'Notification Channel',
          channelDescription: 'For Displaying Notification and Alerts',
          playSound: true,
          onlyAlertOnce: true,
          groupAlertBehavior: GroupAlertBehavior.Children,
          importance: NotificationImportance.High,
          defaultPrivacy: NotificationPrivacy.Private,
          defaultColor: Colors.deepPurple,
          ledColor: Colors.deepPurple,
        ),
      ],
      debug: true,
    );

    if (kDebugMode) {
      await AwesomeNotifications().initialize(
        null, //'resource://drawable/res_app_icon',//
        [
          NotificationChannel(
            channelKey: 'TEST',
            channelName: 'TEST',
            channelDescription: 'Notification tests as alerts',
            playSound: true,
            onlyAlertOnce: true,
            groupAlertBehavior: GroupAlertBehavior.Children,
            locked: true,
            criticalAlerts: true,
            importance: NotificationImportance.Max,
            defaultPrivacy: NotificationPrivacy.Private,
            defaultColor: Colors.deepPurple,
            ledColor: Colors.deepPurple,
          ),
        ],
        debug: true,
      );
    }

    await AwesomeNotifications().initialize(
      null, //'resource://drawable/res_app_icon',//
      [
        NotificationChannel(
          channelKey: 'VIDEO_CALL_CHANNEL',
          channelName: 'Video Call Channel',
          channelDescription:
              'If you disable this channel, you will not receive video call notifications.',
          playSound: true,
          onlyAlertOnce: true,
          groupAlertBehavior: GroupAlertBehavior.Children,
          criticalAlerts: true,
          locked: true,

          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Private,
          defaultColor: Colors.deepPurple,
          ledColor: Colors.deepPurple,
        ),
      ],
      debug: true,
    );

    await AwesomeNotifications().initialize(
      null, //'resource://drawable/res_app_icon',//
      [
        NotificationChannel(
          channelKey: 'AUDIO_CALL_CHANNEL',
          channelName: 'Audio Call Channel',
          channelDescription:
              'If you disable this channel, you will not receive audio call notifications.',
          playSound: true,
          onlyAlertOnce: true,
          groupAlertBehavior: GroupAlertBehavior.Children,
          criticalAlerts: true,
          locked: true,

          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Private,
          defaultColor: Colors.deepPurple,
          ledColor: Colors.deepPurple,
        ),
      ],
      debug: true,
    );

    await AwesomeNotifications().initialize(
      null, //'resource://drawable/res_app_icon',//
      [
        NotificationChannel(
          channelKey: 'UPLOAD_FILE',
          channelName: 'Upload File Channel',
          channelDescription: 'For Uploading Files',
          playSound: true,
          onlyAlertOnce: true,
          groupAlertBehavior: GroupAlertBehavior.Children,
          criticalAlerts: true,
          locked: true,
          importance: NotificationImportance.Max,
          defaultPrivacy: NotificationPrivacy.Private,
          defaultColor: Colors.deepPurple,
          ledColor: Colors.deepPurple,
        ),
      ],
      debug: true,
    );
  }

  showNotification(RemoteMessage message, {bool fromBackGround = false}) async {print("data notificationnn${message.data}");

    Logger().i(
      'this is Data \n${message.data['status']}  \n${message.notification?.android?.channelId} \n${message.data}',
    );

    // Prefer data payload to decide call UI to show, so it works with data-only pushes as well
    final String status = (message.data['status'] ?? '').toString().toUpperCase();
    final String callType = (message.data['callType'] ?? message.data['type'] ?? '')
        .toString()
        .toUpperCase();

    if (status == 'INCOMING') {
      print("incominggggggggggggdata}${message.data['callType']}");
      print("incominggggggggggggdata${message.data}");
      try {
        final userJson = message.data['user'];
        final user = User.fromJson(jsonDecode(userJson));

        if (callType == 'AUDIO') {
          print("incominggggggggggggdata${message.data}");
          CallKitManager().receiveAudioCall(user, message.data, 'AUDIO_CALL_CHANNEL');
        } else if (callType == 'VIDEO') {
          CallKitManager().receiveCall(user, message.data, 'VIDEO_CALL_CHANNEL');
        }
      } catch (e) {
        Logger().e('Error showing incoming call (foreground): $e');
      }
    } else if (status == 'REJECTED' || status == 'MISSED' || status == 'COMPLETE') {
      final callId = message.data['callId'];
      if (callId != null) {
        CallKitManager().callEnd(callId);
      }
    }

    if (message.notification?.android?.channelId == "VIDEO_CALL_CHANNEL") {
      handleVideoCall(message);
    }

    if (message.notification?.android?.channelId == "AUDIO_CALL_CHANNEL") {
      handleAudioCall(message);
    }

    if (message.notification?.android?.channelId == "MESSAGE_CHANNEL") {
      print("Message Channel");
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 0,
          channelKey: "MESSAGE_CHANNEL",
          title: message.notification?.title ?? '',
          body: message.notification?.body ?? '',
          fullScreenIntent: true,
          wakeUpScreen: true,
          criticalAlert: false,
          payload: {"Mene data bheja": "On thune reecve kyou nahi kiya"},
          // category: NotificationCategory.Alarm,
          notificationLayout: NotificationLayout.Default,
          autoDismissible: true,
        ),
      );
    }

    if (message.notification?.android?.channelId == "NOTIFICATION_CHANNEL") {
      if(!fromBackGround){
        return;
      }
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 0,
          channelKey: "NOTIFICATION_CHANNEL",
          title: message.notification?.title ?? '',
          body: message.notification?.body ?? '',
          fullScreenIntent: true,
          wakeUpScreen: true,
          criticalAlert: false,
          payload:
              (message.data != null)
                  ? message.data.map(
                    (key, value) => MapEntry(key, value.toString()),
                  )
                  : null,
          // category: NotificationCategory.Alarm,
          notificationLayout: NotificationLayout.Default,
          autoDismissible: true,
        ),
      );
    }

    if (message.notification?.android?.channelId == "TEST") {
      AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 0,
          channelKey: "TEST",
          title: message.notification?.title ?? '',
          body: "this is from backgound $fromBackGround",
          fullScreenIntent: true,
          wakeUpScreen: true,
          criticalAlert: true,
          payload: {"Mene data bheja": "On thune reecve kyou nahi kiya"},
          // category: NotificationCategory.Alarm,
          notificationLayout: NotificationLayout.Default,
          autoDismissible: false,
          locked: true,
        ),
      );
    }
  }

  // final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  //
  //
  // Future<String?> getToken() async {
  //   if (kDebugMode) {
  //     var d = await FirebaseMessaging.instance.getToken();
  //     return d;
  //   } else {
  //     try {
  //       NotificationSettings settings =
  //           await FirebaseMessaging.instance.requestPermission();
  //
  //       if (settings.authorizationStatus == AuthorizationStatus.authorized) {
  //         String? token = await FirebaseMessaging.instance.getToken();
  //         print('FCM Token: $token');
  //         return token;
  //       }
  //     } catch (e) {
  //       print('Error getting FCM token: $e');
  //       MyHelper.snakeBar(
  //         navigatorKey.currentContext!,
  //         title: 'Failed to get FCM token',
  //         message:
  //             "Please Check Your Internet Connection or Update Your Google Play Services",
  //         type: SnakeBarType.error,
  //       );
  //     }
  //   }
  // }
  //
  // // Initialize Firebase Messaging
  // Future<void> initialize(BuildContext context) async {
  //   // Request notification permissions
  //   NotificationSettings settings = await _firebaseMessaging.requestPermission(
  //     alert: true,
  //     announcement: true,
  //     badge: true,
  //     carPlay: true,
  //     criticalAlert: true,
  //     provisional: true,
  //     sound: true,
  //   );
  //
  //   // Check authorization status
  //   if (settings.authorizationStatus == AuthorizationStatus.authorized) {
  //     print('User granted permission');
  //     getToken();
  //   } else {
  //     print('User declined or has not accepted permission');
  //   }
  //
  //   // Handle foreground messages
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     if (message.notification != null) {
  //       print('Notification Title: ${message.notification!.title}');
  //       print('Notification Body: ${message.notification!.body}');
  //       print('Notification Body: ${message.data}');
  //     }
  //   });
  //
  //   // Handle background and terminated state messages
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     print("running notification");
  //     if (message.notification != null) {
  //       print('Message clicked!');
  //       print('Notification Title: ${message.notification!.title}');
  //       print('Notification Body: ${message.notification!.body}');
  //     }
  //   });
  // }


}
