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
      height: double.infinity, // Remplit tout l'espace disponible
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
        ),
      ),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[100],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoPlayer() {
    if (!_initialized) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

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
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Vidéo centrée avec fit cover
            Center(
              child: AspectRatio(
                aspectRatio: _videoController.value.aspectRatio,
                child: VideoPlayer(_videoController),
              ),
            ),
            
            // Overlay play button
            if (_showPlayButton)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.9),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: const Icon(
                      Icons.play_arrow,
                      size: 48,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            
            // Indicateur vidéo en bas à droite
            if (!_showPlayButton)
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.volume_up, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Icon(Icons.videocam, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            
            // Badge vidéo quand en pause
            if (_showPlayButton)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.play_circle_outline, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Vidéo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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