import 'package:flutter/material.dart';

class AdvancedImageViewerScreen extends StatefulWidget {
  final String imageUrl;
  final String? heroTag;
  final String? imageTitle;

  const AdvancedImageViewerScreen({
    Key? key,
    required this.imageUrl,
    this.heroTag,
    this.imageTitle,
  }) : super(key: key);

  @override
  State<AdvancedImageViewerScreen> createState() => _AdvancedImageViewerScreenState();
}

class _AdvancedImageViewerScreenState extends State<AdvancedImageViewerScreen> {
  final TransformationController _transformationController = TransformationController();
  late TapDownDetails _doubleTapDetails;

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDetails = details;
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final position = _doubleTapDetails.localPosition;
      _transformationController.value = Matrix4.identity()
        ..translate(-position.dx * 2, -position.dy * 2)
        ..scale(3.0);
    }
  }

  Widget _buildInteractiveImage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Image.network(
          widget.imageUrl,
          width: constraints.maxWidth, // Full screen width
          height: constraints.maxHeight, // Full screen height
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
                color: Colors.white,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.white54, size: 60),
                SizedBox(height: 16),
                Text(
                  'Failed to load image',
                  style: TextStyle(color: Colors.white54, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap to go back',
                  style: TextStyle(color: Colors.white38, fontSize: 14),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Image Viewer
            Center(
              child: GestureDetector(
                onDoubleTapDown: _handleDoubleTapDown,
                onDoubleTap: _handleDoubleTap,
                child: widget.heroTag != null
                    ? Hero(
                  tag: widget.heroTag!,
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    panEnabled: true,
                    scaleEnabled: true,
                    minScale: 0.1,
                    maxScale: 5.0,
                    child: _buildInteractiveImage(),
                  ),
                )
                    : InteractiveViewer(
                  transformationController: _transformationController,
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 0.1,
                  maxScale: 5.0,
                  child: _buildInteractiveImage(),
                ),
              ),
            ),

            // App Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: widget.imageTitle != null
                      ? Text(
                    widget.imageTitle!,
                    style: TextStyle(color: Colors.white),
                  )
                      : null,
                  actions: [
                    // IconButton(
                    //   icon: Icon(Icons.download, color: Colors.white),
                    //   onPressed: () {
                    //     _showSnackBar('Download functionality to be implemented');
                    //   },
                    // ),
                    // IconButton(
                    //   icon: Icon(Icons.share, color: Colors.white),
                    //   onPressed: () {
                    //     _showSnackBar('Share functionality to be implemented');
                    //   },
                    // ),
                  ],
                ),
              ),
            ),



          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }
}
