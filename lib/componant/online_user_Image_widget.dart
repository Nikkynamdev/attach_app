import 'package:attach/api/local_db.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:flutter/material.dart';

class OnlineUserImageWidget extends StatelessWidget {
  final String image;
  final bool online;
  final bool busy;
  final bool asset;
  final bool hasStory;
  final String? gender;
  const OnlineUserImageWidget({
    this.gender,
    this.busy = false,
    this.asset = false,
    this.online = true,
    required this.image,
    required this.hasStory,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    print("=========================================");
    print(hasStory);
    return SizedBox(
      height: SC.from_width(48),
      width: SC.from_width(48),
      child: Stack(
        children: [
          // Outer container for the green story border
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: hasStory ? Colors.green : Colors.transparent,
                width: hasStory ? 2 : 0,
              ),
            ),
            child: Container(
              margin: EdgeInsets.all(hasStory ? 2 : 0), // Add margin to separate border from image
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval( // Use ClipOval to ensure the image is circular
                child: asset
                    ? Image.asset(
                  image,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.person),
                  fit: BoxFit.cover,
                  height: double.infinity,
                  width: double.infinity,
                )
                    : Image.network(
                  image,
                  height: double.infinity,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Color.fromRGBO(97, 97, 97, .58),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Online/Busy indicator
          if (online)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                height: SC.from_width(14),
                width: SC.from_width(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: busy ? Colors.orange : Colors.green,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}