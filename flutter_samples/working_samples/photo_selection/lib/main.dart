import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Grid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const ImagePickerScreen(),
    );
  }
}

class ImagePickerScreen extends StatefulWidget {
  const ImagePickerScreen({super.key});

  @override
  State<ImagePickerScreen> createState() => _ImagePickerScreenState();
}

class _ImagePickerScreenState extends State<ImagePickerScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];
  bool _isPicking = false;

  Future<void> _pickImages() => _addImages(_picker.pickMultiImage);

  Future<void> _takePhoto() => _addImages(() async {
    final photo = await _picker.pickImage(source: ImageSource.camera);
    return [if (photo != null) photo]; // null means cancelled.
  });

  Future<void> _addImages(Future<List<XFile>> Function() pick) async {
    setState(() => _isPicking = true);
    try {
      final picked = await pick();
      if (!mounted) return;
      // New picks are added to the existing ones.
      setState(() => _images.addAll(picked));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add images: $e')),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Grid'),
        actions: [
          if (_images.isNotEmpty)
            TextButton(
              onPressed: () => setState(_images.clear),
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isPicking ? null : _pickImages,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Select images'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _isPicking ? null : _takePhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_images.isNotEmpty) ...[
                Text('${_images.length} added'),
                const SizedBox(height: 8),
              ],
              Expanded(child: _buildGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    if (_images.isEmpty) {
      return const Center(child: Text('Select images or take a photo to begin.'));
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _images.length,
      itemBuilder: (context, index) {
        final image = _images[index];
        return ClipRRect(
          key: ObjectKey(image),
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImageViewerScreen(image: image),
                  ),
                ),
                child: buildImage(image, fit: BoxFit.cover, cacheWidth: 400),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  tooltip: 'Remove image',
                  icon: const Icon(Icons.close, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => setState(() => _images.removeAt(index)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shows a picked image on both mobile and web.
Widget buildImage(XFile image, {required BoxFit fit, int? cacheWidth}) {
  // On web, the picked path is a blob URL.
  if (kIsWeb) return Image.network(image.path, fit: fit);
  return Image.file(File(image.path), fit: fit, cacheWidth: cacheWidth);
}

class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({super.key, required this.image});

  final XFile image;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  final TransformationController _controller = TransformationController();
  Offset _tapPosition = Offset.zero;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Double tap zooms in on the tapped point, or resets if already zoomed.
  void _toggleZoom() {
    if (_controller.value != Matrix4.identity()) {
      _controller.value = Matrix4.identity();
      return;
    }
    const scale = 2.5;
    _controller.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        -_tapPosition.dx * (scale - 1),
        -_tapPosition.dy * (scale - 1),
        0,
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _tapPosition = details.localPosition,
        onDoubleTap: _toggleZoom,
        child: InteractiveViewer(
          transformationController: _controller,
          minScale: 1,
          maxScale: 5,
          child: SizedBox.expand(
            child: buildImage(widget.image, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}