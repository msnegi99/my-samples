import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoQuestionPlayer extends StatefulWidget {
  final String url;
  const VideoQuestionPlayer({super.key, required this.url});

  @override
  State<VideoQuestionPlayer> createState() => _VideoQuestionPlayerState();
}

class _VideoQuestionPlayerState extends State<VideoQuestionPlayer> {
  late VideoPlayerController _controller;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await _controller.initialize();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to load video. Check the URL and connection.');
    }
  }

  @override
  void didUpdateWidget(covariant VideoQuestionPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _controller.dispose();
      _ready = false;
      _error = null;
      _initialize();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return Text(_error!, style: const TextStyle(color: Colors.red));
    if (!_ready) return const AspectRatio(
      aspectRatio: 16 / 9,
      child: Center(child: CircularProgressIndicator()),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => setState(() {
                  _controller.value.isPlaying ? _controller.pause() : _controller.play();
                }),
              ),
              IconButton(
                icon: const Icon(Icons.replay),
                onPressed: () => _controller.seekTo(Duration.zero),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
