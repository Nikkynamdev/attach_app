import 'dart:convert';
import 'dart:developer';
import 'package:attach/modles/otp_responce.dart';
import 'package:attach/noticiation/notificationService.dart';
import 'package:attach/providers/audio%20call%20provider.dart';
import 'package:attach/providers/call_kit_mennager.dart';
import 'package:attach/myfile/myast dart file.dart';
import 'package:attach/screens/dash_board_screen/dash_board_screen.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

// Track processed audio call notifications to prevent duplicates
final Set<String> _processedAudioCallIds = {};

handleAudioCall(RemoteMessage message) async {

  var u = User.fromJson(jsonDecode(message.data['user']));
  final callId = message.data['callId'];
  final status = message.data['status'];

  // Check if we've already processed this call with the same status
  final processingKey = '$callId-$status';
  if (_processedAudioCallIds.contains(processingKey)) {
    log('Already processed audio call: $processingKey, skipping...');
    return;
  }

  // Add to processed set
  _processedAudioCallIds.add(processingKey);

  // Clean up old entries periodically
  if (_processedAudioCallIds.length > 100) {
    _processedAudioCallIds.clear();
  }

  if (status == 'INCOMING') {
    CallKitManager().receiveAudioCall(u, message.data, message.notification?.android?.channelId ?? '');
  }
  else if (status == "REJECTED") {
    CallKitManager().callEnd(callId);
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: "AUDIO_CALL_CHANNEL",
        title: "${u.name}",
        body: 'Call Decline',
      ),
    );
    Logger().i("this is context status ${navigatorKey.currentContext == null}");
    _handleAudioCallEnd();
  }
  else if (status == "MISSED") {
    CallKitManager().callEnd(callId);
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: "AUDIO_CALL_CHANNEL",
        title: "${u.name}",
        body: 'Call Not Receive',
      ),
    );
    _handleAudioCallEnd();
  }
  else if (status == "ANSWERED") {
    log("Audio call answered");
    var user = User.fromJson(jsonDecode(message.data['user']));

    if (navigatorKey.currentContext != null) {
      var p = Provider.of<AudioCallProvider>(navigatorKey.currentContext!, listen: false);

      // First close any outgoing call screen properly
      if (p.onOutGoingCallScreen) {
        log("Closing outgoing audio call screen first");
        p.updateOutGoingCallScreen(false);

        // Wait for outgoing screen to close completely
        Future.delayed(Duration(milliseconds: 300), () {
          _joinAudioCall(user, message.data['threadId'], callId);
        });
      } else {
        // No outgoing screen, join call directly
        _joinAudioCall(user, message.data['threadId'], callId);
      }
    }
  }
  else if (status == "COMPLETE") {
    CallKitManager().callEnd(callId);
    _handleAudioCallEnd();
  }
}

void _joinAudioCall(User user, String threadId, String callId) {
  if (navigatorKey.currentContext == null) return;

  var p = Provider.of<AudioCallProvider>(navigatorKey.currentContext!, listen: false);

  // Check if we're already on the call screen
  if (!p.onCallScreen) {
    log("Joining audio call");

    // Close any existing routes to ensure clean navigation
    Navigator.of(navigatorKey.currentContext!).popUntil((route) => route.isFirst);

    // Add a small delay to ensure clean state
    Future.delayed(Duration(milliseconds: 100), () {
      p.joinCall(u: user, threadId: threadId, callId: callId);
    });
  } else {
    log("User is already on audio call screen, skipping navigation");
  }
}

void _handleAudioCallEnd() {
  if (navigatorKey.currentContext != null) {
    var p = Provider.of<AudioCallProvider>(navigatorKey.currentContext!, listen: false);

    // Use a small delay to ensure any ongoing animations complete
    Future.delayed(Duration(milliseconds: 300), () {
      if (p.onCallScreen) {
        p.updateOnCallScreen(false);
      }
      if (p.onOutGoingCallScreen) {
        p.updateOutGoingCallScreen(false);
      }
      p.leaveCall();

      ReplaceAll(
        navigatorKey.currentContext!,
        child: (p0, p1) => DashBoardScreen(),
      );
    });
  }
}