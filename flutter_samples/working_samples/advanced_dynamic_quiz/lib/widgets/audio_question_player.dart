import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class AudioQuestionPlayer extends StatefulWidget {
  final String url;
  const AudioQuestionPlayer({super.key, required this.url});

  @override
  State<AudioQuestionPlayer> createState() => _AudioQuestionPlayerState();
}

class _AudioQuestionPlayerState extends State<AudioQuestionPlayer> {
  late final AudioPlayer _player;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _prepare();
  }

  Future<void> _prepare() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _player.setUrl(widget.url);
    } catch (e) {
      _error = 'Unable to load audio. Check the URL and internet connection.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void didUpdateWidget(covariant AudioQuestionPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _prepare();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Text(_error!, style: const TextStyle(color: Colors.red));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Icon(Icons.graphic_eq, size: 42),
            StreamBuilder<PlayerState>(
              stream: _player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 42,
                      onPressed: () => playing ? _player.pause() : _player.play(),
                      icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
                    ),
                    const Text('Listen to the audio clip'),
                    IconButton(
                      onPressed: () => _player.seek(Duration.zero),
                      icon: const Icon(Icons.replay),
                    ),
                  ],
                );
              },
            ),
            StreamBuilder<Duration>(
              stream: _player.positionStream,
              builder: (context, snapshot) {
                final duration = _player.duration ?? Duration.zero;
                final position = snapshot.data ?? Duration.zero;
                final max = duration.inMilliseconds.toDouble();
                return Slider(
                  min: 0,
                  max: max <= 0 ? 1 : max,
                  value: position.inMilliseconds.clamp(0, max <= 0 ? 1 : max).toDouble(),
                  onChanged: duration == Duration.zero
                      ? null
                      : (value) => _player.seek(Duration(milliseconds: value.round())),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
