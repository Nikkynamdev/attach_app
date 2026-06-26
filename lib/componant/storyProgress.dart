import 'package:flutter/material.dart';

class StoryProgressBar extends StatefulWidget {
  final bool isVideo;
  final Duration duration;
  const StoryProgressBar({this.isVideo = false, required this.duration, super.key});

  @override
  State<StoryProgressBar> createState() => _StoryProgressBarState();
}

class _StoryProgressBarState extends State<StoryProgressBar> with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant StoryProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.dispose();
      _initializeController();
    }
  }

  void _initializeController() {
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  Widget build(BuildContext context) {
    const int segments = 100;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          clipBehavior: Clip.hardEdge,
          margin: EdgeInsets.symmetric(horizontal: 2),
          height: 2,
          decoration: BoxDecoration(
            color: Colors.grey.shade500,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              for (int i = 0; i < segments; i++)
                Expanded(
                  child: Container(
                    color: _controller.value * segments > i ? Colors.white : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}