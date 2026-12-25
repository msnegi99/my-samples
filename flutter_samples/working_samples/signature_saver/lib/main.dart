import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() => runApp(const MaterialApp(
  debugShowCheckedModeBanner: false,
  home: SignaturePage(),
));

class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});
  @override
  State<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends State<SignaturePage> {
  final GlobalKey _canvasKey = GlobalKey();
  final List<List<Offset>> _strokes = [];
  List<Offset>? _active;
  List<File> _saved = [];
  bool _saving = false;
  String? _message;

  bool get _hasSignature => _strokes.any((stroke) => stroke.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<Directory> _signatureFolder() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'signatures'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _loadSaved() async {
    try {
      final dir = await _signatureFolder();
      final files = await dir.list().where((item) =>
          item is File && p.extension(item.path).toLowerCase() == '.png').cast<File>().toList();
      files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      if (mounted) setState(() => _saved = files);
    } catch (e) {
      if (mounted) setState(() => _message = 'Unable to load signatures: $e');
    }
  }

  void _start(DragStartDetails details) {
    if (_saving) return;
    setState(() {
      _active = [details.localPosition];
      _strokes.add(_active!);
      _message = null;
    });
  }

  void _move(DragUpdateDetails details) {
    if (_saving || _active == null) return;
    setState(() => _active!.add(details.localPosition));
  }

  void _end(DragEndDetails details) => _active = null;

  void _clear() {
    if (_saving) return;
    setState(() {
      _strokes.clear();
      _active = null;
      _message = 'Signature cleared.';
    });
  }

  void _check() {
    setState(() => _message = _hasSignature
        ? 'Signature detected on the canvas.'
        : 'No signature has been drawn yet.');
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_hasSignature) {
      setState(() => _message = 'Draw your signature before saving.');
      return;
    }
    setState(() { _saving = true; _message = null; });
    try {
      final boundary = _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('PNG encoding failed');
      final folder = await _signatureFolder();
      final filename = 'signature_${DateTime.now().microsecondsSinceEpoch}.png';
      final file = File(p.join(folder.path, filename));
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await _loadSaved();
      if (mounted) setState(() => _message = 'Saved in app folder: ${file.path}');
    } catch (e) {
      if (mounted) setState(() => _message = 'Could not save signature: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Signature Pad')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('Sign in the box below', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      Container(
        height: 230,
        decoration: BoxDecoration(border: Border.all(color: Colors.blueGrey),
          borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: RepaintBoundary(
          key: _canvasKey,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: _start,
            onPanUpdate: _move,
            onPanEnd: _end,
            child: CustomPaint(
              painter: SignaturePainter(_strokes),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(_hasSignature ? 'Status: Signed' : 'Status: Not signed',
        style: TextStyle(fontWeight: FontWeight.bold,
          color: _hasSignature ? Colors.green.shade700 : Colors.orange.shade800)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(onPressed: _saving ? null : _check,
          icon: const Icon(Icons.verified_outlined), label: const Text('Check')),
        OutlinedButton.icon(onPressed: _saving ? null : _clear,
          icon: const Icon(Icons.clear), label: const Text('Clear')),
        FilledButton.icon(onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save), label: const Text('Save PNG')),
      ]),
      if (_saving) const LinearProgressIndicator(),
      if (_message != null) Padding(padding: const EdgeInsets.symmetric(vertical: 12),
        child: SelectableText(_message!)),
      const Divider(height: 32),
      Text('Saved signatures (${_saved.length})',
        style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      if (_saved.isEmpty) const Text('No saved signatures yet.'),
      ..._saved.map((file) => Card(child: ListTile(
        leading: SizedBox(width: 76, height: 56,
          child: Image.file(file, fit: BoxFit.contain, key: ValueKey(file.path))),
        title: Text(p.basename(file.path)),
        subtitle: const Text('Saved in app documents/signatures'),
        onTap: () => showDialog<void>(context: context,
          builder: (context) => AlertDialog(
            title: const Text('Saved signature'),
            content: Image.file(file),
            actions: [TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Close'))],
          )),
      ))),
    ]),
  );
}

class SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  const SignaturePainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.white, BlendMode.src);
    final pen = Paint()..color = Colors.black..strokeWidth = 3
      ..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.5, Paint()..color = Colors.black);
      } else {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (final point in stroke.skip(1)) {
          path.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(path, pen);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) => true;
}
