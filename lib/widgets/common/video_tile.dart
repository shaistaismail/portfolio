import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Simple network video player (tap = play / pause).
class VideoTile extends StatefulWidget {
  final String url;
  const VideoTile({super.key, required this.url});

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  late final VideoPlayerController _c;
  bool _ready = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c.addListener(() {
      if (mounted) setState(() {});
    });
    _c.initialize().then((_) {
      if (mounted) setState(() => _ready = true);
    }).catchError((_) {
      if (mounted) setState(() => _error = true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return const ColoredBox(
        color: Colors.black12,
        child: Center(child: Text('Video load nahi hui', style: TextStyle(color: Colors.black54))),
      );
    }
    if (!_ready) return const Center(child: CircularProgressIndicator());

    final playing = _c.value.isPlaying;
    return GestureDetector(
      onTap: () => playing ? _c.pause() : _c.play(),
      child: Stack(alignment: Alignment.center, children: [
        const ColoredBox(color: Colors.black, child: SizedBox.expand()),
        AspectRatio(aspectRatio: _c.value.aspectRatio, child: VideoPlayer(_c)),
        if (!playing)
          Container(
            decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(_c, allowScrubbing: true, padding: const EdgeInsets.only(top: 8)),
        ),
      ]),
    );
  }
}