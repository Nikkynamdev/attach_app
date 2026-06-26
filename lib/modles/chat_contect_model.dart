// To parse this JSON data, do
//
//     final chatContact = chatContactFromJson(jsonString);

import 'dart:convert';

import 'package:attach/modles/home_data_responce_model.dart';

List<ChatContact> chatContactFromJson(String str) => List<ChatContact>.from(json.decode(str).map((x) => ChatContact.fromJson(x)));

String chatContactToJson(List<ChatContact> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ChatContact {
  String? id;
  ErId? userId;
  ErId? adminId;
  ErId? listenerId;
  ErId? user;
  bool? isActive;
  LastMessage? lastMessage;
  bool? chatThread;
  bool? isListenerFirstMessage;
  bool? isBroadcast;
  String? broadcastType;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? unseenCount;
  List<Story>? storyArray; // Added story array

  ChatContact({
    this.id,
    this.userId,
    this.adminId,
    this.listenerId,
    this.user,
    this.isActive,
    this.lastMessage,
    this.chatThread,
    this.isListenerFirstMessage,
    this.isBroadcast,
    this.broadcastType,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.unseenCount,
    this.storyArray,
  });

  factory ChatContact.fromJson(Map<String, dynamic> json) => ChatContact(
    id: json["_id"],
    userId: json["userId"] == null ? null : ErId.fromJson(json["userId"]),
    adminId: json["adminId"] == null ? null : ErId.fromJson(json["adminId"]),
    listenerId: json["listenerId"] == null ? null : ErId.fromJson(json["listenerId"]),
    user: json["user"] == null ? null : ErId.fromJson(json["user"]),
    isActive: json["isActive"],
    lastMessage: json["lastMessage"] == null ? null : LastMessage.fromJson(json["lastMessage"]),
    chatThread: json["chatThread"],
    isListenerFirstMessage: json["isListenerFirstMessage"],
    isBroadcast: json["isBroadcast"],
    broadcastType: json["broadcastType"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
    updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    v: json["__v"],
    unseenCount: json["unseenCount"],
    storyArray: json["storyArray"] == null ? [] : List<Story>.from(json["storyArray"].map((x) => Story.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "userId": userId?.toJson(),
    "adminId": adminId?.toJson(),
    "listenerId": listenerId?.toJson(),
    "user": user?.toJson(),
    "isActive": isActive,
    "lastMessage": lastMessage?.toJson(),
    "chatThread": chatThread,
    "isListenerFirstMessage": isListenerFirstMessage,
    "isBroadcast": isBroadcast,
    "broadcastType": broadcastType,
    "createdAt": createdAt?.toIso8601String(),
    "updatedAt": updatedAt?.toIso8601String(),
    "__v": v,
    "unseenCount": unseenCount,
    "storyArray": storyArray == null ? [] : List<dynamic>.from(storyArray!.map((x) => x.toJson())),
  };

  // Helper method to get the correct user for display
  ErId? get displayUser {
    if (user != null) return user;
    if (listenerId != null) return listenerId;
    if (adminId != null) return adminId;
    if (userId != null) return userId;
    return null;
  }

  // Helper method to check if user has stories
  bool get hasStories {
    return storyArray != null && storyArray!.isNotEmpty;
  }
}

class LastMessage {
  String? id;
  Sender? sender;
  bool? seen;
  String? message;
  String? media;
  String? mediaType;
  String? status;
  DateTime? createdAt;

  LastMessage({
    this.id,
    this.sender,
    this.seen,
    this.message,
    this.media,
    this.mediaType,
    this.status,
    this.createdAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) => LastMessage(
    id: json["_id"],
    sender: json["sender"] == null ? null : Sender.fromJson(json["sender"]),
    seen: json["seen"],
    message: json["message"],
    media: json["media"],
    mediaType: json["mediaType"],
    status: json["status"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "sender": sender?.toJson(),
    "seen": seen,
    "message": message,
    "media": media,
    "mediaType": mediaType,
    "status": status,
    "createdAt": createdAt?.toIso8601String(),
  };
}

class Sender {
  String? id;
  String? name;

  Sender({
    this.id,
    this.name,
  });

  factory Sender.fromJson(Map<String, dynamic> json) => Sender(
    id: json["_id"],
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "name": name,
  };
}

class ErId {
  String? id;
  String? image;
  String? name;
  bool? userVerified;
  String? userType;
  bool? online;
  bool? isBusy;
  DateTime? lastSeen;
  bool? haveStory;
  SetAvailability? setAvailability;
  List<Story>? storyArray; // Added story array to ErId as well

  ErId({
    this.id,
    this.name,
    this.isBusy,
    this.image,
    this.userVerified,
    this.userType,
    this.online,
    this.lastSeen,
    this.haveStory,
    this.setAvailability,
    this.storyArray,
  });

  factory ErId.fromJson(Map<String, dynamic> json) => ErId(
    id: json["_id"],
    name: json["name"],
    isBusy: json["isBusy"],
    image: json["image"],
    userVerified: json["userVerified"],
    userType: json["userType"],
    online: json["online"],
    haveStory: json["haveStory"],
    lastSeen: json["lastSeen"] == null ? null : DateTime.parse(json["lastSeen"]),
    setAvailability: json["setAvailability"] == null ? null : SetAvailability.fromJson(json["setAvailability"]),
    storyArray: json["storyArray"] == null ? [] : List<Story>.from(json["storyArray"].map((x) => Story.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "name": name,
    'image': image,
    "userVerified": userVerified,
    "userType": userType,
    "online": online,
    "isBusy": isBusy,
    "lastSeen": lastSeen?.toIso8601String(),
    "haveStory": haveStory,
    "setAvailability": setAvailability?.toJson(),
    "storyArray": storyArray == null ? [] : List<dynamic>.from(storyArray!.map((x) => x.toJson())),
  };

  // Helper method to check if this user has stories
  bool get hasStories {
    return storyArray != null && storyArray!.isNotEmpty;
  }
}

// Story model (you might already have this, but adding for completeness)
class Story {
  String? id;
  String? imageOrVideo;
  String? mediaType;
  bool? seen;
  bool? isLike;
  int? seenCount;
  int? likeCount;
  DateTime? createdAt;

  Story({
    this.id,
    this.imageOrVideo,
    this.mediaType,
    this.seen,
    this.isLike,
    this.seenCount,
    this.likeCount,
    this.createdAt,
  });

  factory Story.fromJson(Map<String, dynamic> json) => Story(
    id: json["_id"],
    imageOrVideo: json["imageOrVideo"],
    mediaType: json["mediaType"],
    seen: json["seen"],
    isLike: json["isLike"],
    seenCount: json["seenCount"],
    likeCount: json["likeCount"],
    createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
  );

  Map<String, dynamic> toJson() => {
    "_id": id,
    "imageOrVideo": imageOrVideo,
    "mediaType": mediaType,
    "seen": seen,
    "isLike": isLike,
    "seenCount": seenCount,
    "likeCount": likeCount,
    "createdAt": createdAt?.toIso8601String(),
  };
}