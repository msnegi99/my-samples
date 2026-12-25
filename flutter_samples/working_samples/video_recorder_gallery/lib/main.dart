import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_compress_next/video_compress_next.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: RecordHome()),
);

class RecordHome extends StatefulWidget {
  const RecordHome({super.key});

  @override
  State<RecordHome> createState() => _RecordHomeState();
}

class _RecordHomeState extends State<RecordHome> {
  final _picker = ImagePicker();
  List<File> videos = [];
  bool busy = false;
  double? progress; // 0 to 1 while compressing, otherwise null
  static const _videoTypes = ['.mp4', '.mov', '.m4v', '.3gp', '.webm', '.mkv'];
  String? error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<Directory> _folder() async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(docs.path, 'recorded_videos'));
    if (!await folder.exists()) await folder.create(recursive: true);
    return folder;
  }

  Future<void> _refresh() async {
    final folder = await _folder();
    final items = await folder
        .list()
        .where(
          (e) =>
      e is File &&
          _videoTypes.contains(p.extension(e.path).toLowerCase()),
    )
        .cast<File>()
        .toList();
    items.sort(
          (a, b) => b.statSync().modified.compareTo(a.statSync().modified),);
    if (mounted) setState(() => videos = items);
  }

  // Returns the file to keep: the compressed copy, or the original when
  // compression fails or would not make it smaller.
  Future<File> _compress(File original) async {
    try {
      final task = VideoCompressor.compress(
        original.path,
        options: const CompressOptions(
          maxShortSide: 720, // 720p; use 480 for smaller files
          codec: VideoCodec.h264, // plays on the widest range of devices
        ),
      );
      final updates = task.progress.listen((value) {
        if (mounted) setState(() => progress = value);
      }, onError: (_) {});

      try {
        final result = await task.result;
        final compressed = File(result.path);
        final before = await original.length();
        final after = await compressed.length();
        if (after >= before) {
          await compressed.delete();
          _notify('Already small enough, so the original was kept.');
          return original;
        }
        _notify('Compressed from ${_size(before)} to ${_size(after)}.');
        return compressed;
      } finally {
        await updates.cancel();
      }
    } on VideoCompressException catch (e) {
      _notify('Compression failed, so the original was kept. ${e.message}');
      return original;
    }
  }

  String _size(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Records with the camera, or selects an existing video from the gallery.
  Future<void> _addVideo(ImageSource source) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final captured = await _picker.pickVideo(source: source);
      if (captured == null) return;
      final video = await _compress(File(captured.path));
      final folder = await _folder();
      final extension = p.extension(video.path).toLowerCase();
      final safeExt = _videoTypes.contains(extension) ? extension : '.mp4';
      final destination = p.join(
        folder.path,
        '${source == ImageSource.camera ? 'recording' : 'selected'}_${DateTime.now().microsecondsSinceEpoch}$safeExt',
      );
      final saved = await video.copy(destination);
      // Remove the temporary compressed file once it has been saved.
      if (video.path != captured.path) await video.delete();
      // The grid sorts by date, so this puts the new video first.
      await saved.setLastModified(DateTime.now());
      await _refresh();
    } catch (e) {
      if (mounted) setState(() => error = 'Could not add video: $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          progress = null;
        });
      }
    }
  }

  // Asks first, because a deleted video cannot be recovered.
  Future<void> _delete(File video) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete video?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      if (await video.exists()) await video.delete();
      await _refresh();
      _notify('Video deleted.');
    } catch (e) {
      _notify('Could not delete video: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My Video Recordings')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: busy ? null : () => _addVideo(ImageSource.camera),
            icon: const Icon(Icons.videocam),
            label: const Text('Record a video'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _addVideo(ImageSource.gallery),
            icon: const Icon(Icons.video_library),
            label: const Text('Select a video'),
          ),
          if (busy) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            if (progress != null)
              Text(
                'Compressing ${(progress! * 100).round()}%',
                textAlign: TextAlign.center,
              ),
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 20),
          Text('My videos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Expanded(
            child: videos.isEmpty
                ? const Center(
              child: Text('Record or select a video to see it here.'),
            )
                : GridView.builder(
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: videos.length,
              itemBuilder: (context, index) => VideoTile(
                key: ValueKey(videos[index].path),
                file: videos[index],
                onDelete: () => _delete(videos[index]),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VideoPlayback(file: videos[index]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class VideoTile extends StatefulWidget {
  final File file;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const VideoTile({
    super.key,
    required this.file,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  late final Future<Uint8List?> thumbnail;

  @override
  void initState() {
    super.initState();
    thumbnail = VideoThumbnail.thumbnailData(
      video: widget.file.path,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 320,
      quality: 75,
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: widget.onTap,
    borderRadius: BorderRadius.circular(12),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List?>(
            future: thumbnail,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return Image.memory(snapshot.data!, fit: BoxFit.cover);
              }
              return const ColoredBox(
                color: Color(0xFF263238),
                child: Icon(Icons.movie, color: Colors.white54, size: 48),
              );
            },
          ),
          const Center(
            child: Icon(Icons.play_circle_fill, color: Colors.white, size: 52),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: widget.onDelete,
              tooltip: 'Delete video',
              icon: const Icon(Icons.close),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(6),
              child: Text(
                p.basename(widget.file.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class VideoPlayback extends StatefulWidget {
  final File file;

  const VideoPlayback({super.key, required this.file});

  @override
  State<VideoPlayback> createState() => _VideoPlaybackState();
}

class _VideoPlaybackState extends State<VideoPlayback> {

  late final VideoPlayerController controller;
  late final Future<void> initialized;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.file(widget.file);
    initialized = controller.initialize();
    controller.addListener(_update);
    controller.play();
  }

  void _update() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    controller.removeListener(_update);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text('Play video')),
      body: Center(
        child: FutureBuilder<void>(
          future: initialized,
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return Text('Cannot play video: ${snapshot.error}');
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
                VideoProgressIndicator(
                  controller,
                  allowScrubbing: true,
                  padding: const EdgeInsets.all(12),
                ),
                IconButton(
                  iconSize: 56,
                  onPressed: () => controller.value.isPlaying
                      ? controller.pause()
                      : controller.play(),
                  icon: Icon(
                    controller.value.isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}