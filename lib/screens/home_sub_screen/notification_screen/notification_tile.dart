import 'package:attach/const/app_constante.dart';
import 'package:attach/modles/notification%20model.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/other/date_time_manager.dart';
import 'package:flutter/material.dart';

class NotificationTile extends StatefulWidget {
  final bool showTopRadius;
  final bool showBottomRadius;
  final NotificationModel notification;

  const NotificationTile({
    super.key,
    required this.notification,
    this.showTopRadius = true,
    this.showBottomRadius = true,
  });

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  // Helper method to check if text will overflow
  bool _hasTextOverflow(String text, TextStyle style, double maxWidth, int maxLines) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    return textPainter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.notification.message ?? '';
    final textStyle = Const.font_400_14(context);
    final maxWidth = MediaQuery.of(context).size.width - SC.from_width(45) - 30;

    // Check if the message needs expansion (has more than one line)
    final needsExpansion = _hasTextOverflow(message, textStyle!, maxWidth, 1);

    return GestureDetector(
      onTap: needsExpansion ? _toggleExpansion : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(widget.showTopRadius ? 10 : 0),
            topRight: Radius.circular(widget.showTopRadius ? 10 : 0),
            bottomLeft: Radius.circular(widget.showBottomRadius ? 10 : 0),
            bottomRight: Radius.circular(widget.showBottomRadius ? 10 : 0),
          ),
          color: (widget.notification.seen ?? false) ? null : Const.primeColor,
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: SC.from_width(45),
                height: SC.from_width(45),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Const.scaffoldColor,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.notifications_outlined,
                  color: Colors.white,
                  size: SC.from_width(25),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.notification.title ?? '',
                      style: Const.font_700_16(context, size: SC.from_width(18)),
                    ),
                    const SizedBox(height: 4),
                    // Text with expandable functionality
                    needsExpansion ? _buildExpandableText(message, textStyle) : _buildNormalText(message, textStyle),

                    // Spacer that pushes date/time down when expanded
                    if (needsExpansion)
                      SizeTransition(
                        sizeFactor: _animation,
                        axis: Axis.vertical,
                        child: const SizedBox(height: 25), // Adjust this value
                      ),
                   if(_isExpanded)
                    Align(
                        alignment: Alignment.centerRight,
                        child: _buildDateTimeColumn(needsExpansion)),
                  ],
                ),
              ),
              // Date and time column - positioned properly
              if(!_isExpanded)
                Align(
                    alignment: Alignment.centerRight,
                    child: _buildDateTimeColumn(needsExpansion)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeColumn(bool needsExpansion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Top section with date/time (always visible)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateTimeManager().timeAgo(widget.notification.createdAt ?? DateTime.now()),
                style: Const.font_400_12(context),
              ),
              const SizedBox(height: 4),
              Text(
                DateTimeManager().formatTime12Hour(
                  widget.notification.createdAt ?? DateTime.now(),
                  showDate: true,
                  showYear: true,
                  time: false,
                ),
                style: Const.font_400_12(context, color: Const.yellow),
              ),
            ],
          ),
        ),

        // Arrow icon (only for expandable notifications)
        if (needsExpansion) ...[
          const SizedBox(height: 8),
          RotationTransition(
            turns: Tween(begin: 0.0, end: 0.5).animate(_animation),
            child: Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNormalText(String message, TextStyle textStyle) {
    return Text(
      message,
      style: textStyle,
    );
  }

  Widget _buildExpandableText(String message, TextStyle textStyle) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 300),
      firstChild: Text(
        message,
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      secondChild: Text(
        message,
        style: textStyle,
      ),
      crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
    );
  }
}