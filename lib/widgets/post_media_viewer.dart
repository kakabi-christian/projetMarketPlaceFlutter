import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class PostMediaViewer extends StatefulWidget {
  final String mediaUrl;
  final bool isVideo;

  const PostMediaViewer({
    Key? key,
    required this.mediaUrl,
    required this.isVideo,
  }) : super(key: key);

  @override
  State<PostMediaViewer> createState() => _PostMediaViewerState();
}

class _PostMediaViewerState extends State<PostMediaViewer> {
  late VideoPlayerController _videoController;
  bool _initialized = false;
  bool _showPlayButton = true;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) _initializeVideoPlayer();
  }

  void _videoListener() {
    final bool isFinished = _videoController.value.position >= _videoController.value.duration;
    if (isFinished && !_videoController.value.isPlaying) {
      _videoController.seekTo(Duration.zero);
      setState(() => _showPlayButton = true);
    }
  }

  void _initializeVideoPlayer() {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.mediaUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _initialized = true);
          _videoController.addListener(_videoListener);
        }
      }).catchError((error) {
        print("Erreur vidéo: $error");
        if (mounted) setState(() => _initialized = false);
      });
  }

  @override
  void dispose() {
    if (widget.isVideo) {
      _videoController.removeListener(_videoListener);
      _videoController.dispose();
    }
    super.dispose();
  }

  Widget _buildImage() {
    return Image.network(
      widget.mediaUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: 250,
      errorBuilder: (context, error, stackTrace) =>
          const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildVideoPlayer() {
    if (!_initialized) return const SizedBox(height: 250, child: Center(child: CircularProgressIndicator()));
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (_videoController.value.isPlaying) {
            _videoController.pause();
            _showPlayButton = true;
          } else {
            _videoController.play();
            _showPlayButton = false;
          }
        });
      },
      child: AspectRatio(
        aspectRatio: _videoController.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_videoController),
            if (_showPlayButton)
              Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: Icon(Icons.play_circle_fill, size: 80, color: Colors.white),
                ),
              ),
            if (!_videoController.value.isBuffering && !_videoController.value.isPlaying && _showPlayButton)
              const Positioned(
                bottom: 10,
                right: 10,
                child: Icon(Icons.volume_up, color: Colors.white),
              )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.isVideo ? _buildVideoPlayer() : _buildImage();
  }
}
