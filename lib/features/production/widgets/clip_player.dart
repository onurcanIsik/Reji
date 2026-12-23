import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Plays a clip silently in a loop.
class ClipPlayer extends HookWidget {
  const ClipPlayer(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) {
    final player = useMemoized(Player.new);
    final controller = useMemoized(() => VideoController(player), [player]);
    useEffect(() => player.dispose, [player]);
    useEffect(() {
      player
        ..setPlaylistMode(PlaylistMode.single)
        ..setVolume(0)
        ..open(Media(Uri.file(path).toString()));
      return null;
    }, [path]);

    return Video(
      controller: controller,
      controls: NoVideoControls,
      fit: BoxFit.cover,
    );
  }
}
