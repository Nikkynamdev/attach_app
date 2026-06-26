import 'dart:convert';
import 'dart:developer';

import 'package:attach/modles/otp_responce.dart';
import 'package:attach/myfile/myast%20dart%20file.dart';
import 'package:attach/noticiation/notificationService.dart';
import 'package:attach/providers/call_kit_mennager.dart';
import 'package:attach/providers/videoCallProvider.dart';
import 'package:attach/screens/dash_board_screen/inbox/tabs/videoCallScreen.dart';
import 'package:attach/screens/dash_board_screen/dash_board_screen.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';

import 'package:provider/provider.dart';

// Track processed notifications to prevent duplicates
final Set<String> _processedCallIds = {};

handleVideoCall(RemoteMessage message) async {
  User _parseUser(dynamic raw) {
    try {
      if (raw == null) return User();
      if (raw is String) return User.fromJson(jsonDecode(raw));
      if (raw is Map<String, dynamic>) return User.fromJson(raw);
      return User.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      log('User parse error: $e');
      return User();
    }
  }

  var u = _parseUser(message.data['user']);
  final callId = message.data['callId'];
  final status = message.data['status'];

  // Check if we've already processed this call with the same status
  final processingKey = '$callId-$status';
  if (_processedCallIds.contains(processingKey)) {
    log('Already processed call: $processingKey, skipping...');
    return;
  }

  // Add to processed set
  _processedCallIds.add(processingKey);

  // Clean up old entries periodically (optional, to prevent memory leaks)
  if (_processedCallIds.length > 100) {
    _processedCallIds.clear();
  }

  if (status == 'INCOMING') {
    CallKitManager().receiveCall(u, message.data, message.notification?.android?.channelId ?? '');
  }
  else if (status == "REJECTED") {
    CallKitManager().callEnd(callId);
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: "VIDEO_CALL_CHANNEL",
        title: "${u.name}",
        body: 'Call Decline',
      ),
    );
    _handleCallEnd();
  }
  else if (status == "MISSED") {
    CallKitManager().callEnd(callId);
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 0,
        channelKey: "VIDEO_CALL_CHANNEL",
        title: "${u.name}",
        body: 'Call Not Receive',
      ),
    );
    _handleCallEnd();
  }
  else if (status == "ANSWERED") {
    print("aswerrrrrrrrrrrrrrrrrrrrrr");
    log("call answered");
    log("user = ${message.data['user']}  \n call id = $callId \n threadId = ${message.data['threadId']}");
    var user = _parseUser(message.data['user']);

    log('context = ${navigatorKey.currentContext}');

    if (navigatorKey.currentContext != null) {
      log("context is not null");
      var p = Provider.of<VideoCallProvider>(navigatorKey.currentContext!, listen: false);
      log("Checking if user is on call screen ${p.isOnCallScreen} or ${p.outGoingCallScreen}");

      // First close any outgoing call screen properly
      if (p.outGoingCallScreen) {
        log("Closing outgoing call screen first");
        p.updateOutGoingCallStatus(false);

        // Wait for outgoing screen to close completely
        Future.delayed(Duration(milliseconds: 300), () {
          _navigateToVideoCallScreen(user, callId, message.data['threadId']);
        });
      } else {
        // No outgoing screen, navigate directly
        _navigateToVideoCallScreen(user, callId, message.data['threadId']);
      }
    }
  }
  else if (status == "COMPLETE") {
    CallKitManager().callEnd(callId);
    _handleCallEnd();
  }
}

void _navigateToVideoCallScreen(User user, String callId, String channelId) {
  if (navigatorKey.currentContext == null) return;

  var p = Provider.of<VideoCallProvider>(navigatorKey.currentContext!, listen: false);

  // Check if we're already on the call screen
  if (!p.isOnCallScreen) {
    log("Navigating to video call screen");

    // Close any existing routes to ensure clean navigation
    Navigator.of(navigatorKey.currentContext!).popUntil((route) => route.isFirst);

    // Add a small delay to ensure clean state
    Future.delayed(Duration(milliseconds: 10), () {
      RoutTo(
        navigatorKey.currentContext!,
        child: (p0, p1) => VideoCallScreen(
          user: user,
          callId: callId,
          channelId: channelId,
        ),
      );
    });
  } else {
    log("User is already on call screen, skipping navigation");
  }
}

void _handleCallEnd() {
  if (navigatorKey.currentContext != null) {
    var p = Provider.of<VideoCallProvider>(navigatorKey.currentContext!, listen: false);

    // Use a small delay to ensure any ongoing animations complete
    Future.delayed(Duration(milliseconds: 300), () {
      if (p.isOnCallScreen) {
        p.onCall(false);
      }
      if (p.outGoingCallScreen) {
        p.updateOutGoingCallStatus(false);
      }

      p.leaveCall();

      ReplaceAll(
        navigatorKey.currentContext!,
        child: (p0, p1) => DashBoardScreen(),
      );
    });
  }
}