import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const MaterialApp(
  debugShowCheckedModeBanner: false,
  home: VideoPickerPage(),
));

class VideoPickerPage extends StatefulWidget {
  const VideoPickerPage({super.key});
  @override
  State<VideoPickerPage> createState() => _VideoPickerPageState();
}

class _VideoPickerPageState extends State<VideoPickerPage> {
  VideoPlayerController? _controller;
  bool _loading = false;
  String? _error;

  Future<void> _selectVideo() async {
    if (_loading) return;
    setState(() { _loading = true; _error = null; });
    VideoPlayerController? next;
    try {
      final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      next = VideoPlayerController.file(File(picked.path));
      await next.initialize();
      if (!mounted) { await next.dispose(); return; }
      final old = _controller;
      setState(() => _controller = next);
      next.addListener(_refresh);
      old?.removeListener(_refresh);
      await old?.dispose();
      await next.play();
    } catch (e) {
      if (next != null && next != _controller) await next.dispose();
      if (mounted) setState(() => _error = 'Could not open video: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _refresh() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    _controller?.removeListener(_refresh);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Video Picker & Player')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FilledButton.icon(
            onPressed: _loading ? null : _selectVideo,
            icon: const Icon(Icons.video_library),
            label: const Text('Select video'),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null) Padding(
            padding: const EdgeInsets.all(12),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 24),
          if (player == null || !player.value.isInitialized)
            const Expanded(child: Center(child: Text('Select a video to play it.')))
          else ...[
            AspectRatio(
              aspectRatio: player.value.aspectRatio > 0 ? player.value.aspectRatio : 16 / 9,
              child: VideoPlayer(player),
            ),
            VideoProgressIndicator(player, allowScrubbing: true,
              padding: const EdgeInsets.symmetric(vertical: 16)),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton(
                iconSize: 52,
                tooltip: player.value.isPlaying ? 'Pause' : 'Play',
                onPressed: () => player.value.isPlaying ? player.pause() : player.play(),
                icon: Icon(player.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
              ),
              IconButton(
                icon: const Icon(Icons.replay), tooltip: 'Restart',
                onPressed: () async { await player.seekTo(Duration.zero); await player.play(); },
              ),
            ]),
          ],
        ]),
      ),
    );
  }
}
