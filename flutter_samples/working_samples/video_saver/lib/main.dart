import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:video_compress_next/video_compress.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const MaterialApp(home: VideoHome(), debugShowCheckedModeBanner: false));

class VideoHome extends StatefulWidget {
  const VideoHome({super.key});
  @override
  State<VideoHome> createState() => _VideoHomeState();
}

class _VideoHomeState extends State<VideoHome> {
  File? selected;
  Uint8List? thumbnail;
  bool busy = false;
  String status = 'Select a video to get started';
  List<File> saved = [];

  @override
  void initState() {
    super.initState();
    loadSaved();
  }

  Future<Directory> videoDirectory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'compressed_videos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> loadSaved() async {
    final dir = await videoDirectory();
    final files = dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.mp4')).toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    if (mounted) setState(() => saved = files);
  }

  Future<void> pickVideo() async {
    if (busy) return;
    try {
      final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() { busy = true; status = 'Generating thumbnail...'; thumbnail = null; selected = File(picked.path); });
      final bytes = await VideoCompress.getByteThumbnail(picked.path, quality: 70, position: -1);
      if (mounted) setState(() { thumbnail = bytes; status = 'Ready to compress'; });
    } catch (e) {
      if (mounted) setState(() => status = 'Could not select video: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> compressAndSave() async {
    final source = selected;
    if (source == null || busy) return;
    setState(() { busy = true; status = 'Compressing video...'; });
    try {
      final result = await VideoCompress.compressVideo(source.path,
        quality: VideoQuality.MediumQuality, deleteOrigin: false, includeAudio: true);
      if (result?.path == null) throw StateError('Compression produced no file');
      final dir = await videoDirectory();
      final target = File(p.join(dir.path, 'video_${DateTime.now().microsecondsSinceEpoch}.mp4'));
      await File(result!.path!).copy(target.path);
      await loadSaved();
      if (mounted) setState(() => status = 'Saved: ${target.path}');
    } catch (e) {
      if (mounted) setState(() => status = 'Compression failed: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void openVideo(File file) => Navigator.push(context,
    MaterialPageRoute(builder: (_) => VideoScreen(file: file)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Video Compressor')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      FilledButton.icon(onPressed: busy ? null : pickVideo,
        icon: const Icon(Icons.video_library), label: const Text('Select video')),
      const SizedBox(height: 16),
      if (selected != null) ...[
        InkWell(onTap: busy ? null : () => openVideo(selected!),
          child: ClipRRect(borderRadius: BorderRadius.circular(12),
            child: SizedBox(height: 210, child: Stack(fit: StackFit.expand, children: [
              thumbnail != null ? Image.memory(thumbnail!, fit: BoxFit.cover)
                  : const ColoredBox(color: Colors.black12, child: Icon(Icons.movie, size: 64)),
              const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white)),
            ]))),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: busy ? null : compressAndSave,
          icon: const Icon(Icons.compress), label: const Text('Compress and save')),
      ],
      if (busy) const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
      Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: SelectableText(status)),
      const Divider(),
      Text('Saved videos (app documents)', style: Theme.of(context).textTheme.titleLarge),
      if (saved.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('No compressed videos yet.')),
      ...saved.map((file) => ListTile(
        leading: const Icon(Icons.video_file),
        title: Text(p.basename(file.path)),
        subtitle: Text('${(file.lengthSync() / 1048576).toStringAsFixed(2)} MB'),
        trailing: const Icon(Icons.play_arrow),
        onTap: () => openVideo(file),
      )),
    ]),
  );
}

class VideoScreen extends StatefulWidget {
  final File file;
  const VideoScreen({super.key, required this.file});
  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late final VideoPlayerController controller;
  late final Future<void> ready;
  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.file(widget.file);
    ready = controller.initialize().then((_) { if (mounted) setState(() {}); });
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(p.basename(widget.file.path))),
    body: Center(child: FutureBuilder<void>(future: ready, builder: (context, snapshot) {
      if (snapshot.hasError) return Text('Unable to play video: ${snapshot.error}');
      if (snapshot.connectionState != ConnectionState.done) return const CircularProgressIndicator();
      return Column(mainAxisSize: MainAxisSize.min, children: [
        AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller)),
        IconButton(iconSize: 48, icon: Icon(controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
          onPressed: () async { controller.value.isPlaying ? await controller.pause() : await controller.play(); setState(() {}); }),
      ]);
    })),
  );
}
