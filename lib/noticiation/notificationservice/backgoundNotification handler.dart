import 'dart:io';
import 'dart:convert';

import 'package:android_intent_plus/android_intent.dart';
import 'package:attach/api/local_db.dart';
import 'package:attach/bd/bg_main.dart';
import 'package:attach/noticiation/notificationService.dart';
import 'package:attach/providers/call_kit_mennager.dart';
import 'package:attach/modles/otp_responce.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Make sure Firebase is initialized
  print('🔔 Background message received: ${message.messageId}');

  try {
     DB().saveSomeDate(message.data);
  } catch (e) {

    print('Error parsing JSON: $e');


  }






  // Show system incoming call UI when the app is terminated/background
  final notifChannelId = message.notification?.android?.channelId ?? '';
  final status = message.data['status'];
  final callType = (message.data['callType'] ?? message.data['type'] ?? '').toString().toUpperCase();
  if (status == 'INCOMING') {
    try {
      final userJson = message.data['user'];
      final user = User.fromJson(jsonDecode(userJson));

      // Determine target channel using notification channelId or data callType fallback
      final isAudio = notifChannelId == 'AUDIO_CALL_CHANNEL' || callType == 'AUDIO';
      final isVideo = notifChannelId == 'VIDEO_CALL_CHANNEL' || callType == 'VIDEO';

      if (isAudio) {
        CallKitManager().receiveAudioCall(user, message.data, 'AUDIO_CALL_CHANNEL');
      } else if (isVideo) {
        CallKitManager().receiveCall(user, message.data, 'VIDEO_CALL_CHANNEL');
      }
    } catch (e) {
      Logger().e('Error showing incoming call in background: $e');
    }
  } else if (status == 'REJECTED' || status == 'MISSED' || status == 'COMPLETE') {
    final callId = message.data['callId'];
    if (callId != null) {
      CallKitManager().callEnd(callId);
    }
  }
}