part of 'render_service.dart';

typedef _Start = Future<Process> Function(
  List<String> arguments, {
  bool keepInput,
});

/// Draws every frame like the preview does and hands them to FFmpeg, which
/// adds the sound.
class _VideoRender {
  _VideoRender(
    this.job,
    this.output, {
    required this.start,
    required this.onProgress,
  }) : plan = VideoPlan(job.clips);

  final RenderJob job;
  final String output;
  final _Start start;
  final ValueChanged<double> onProgress;
  final VideoPlan plan;

  final _sources = <VideoSegment, _Pictures?>{};
  final _inputs = <String>[];
  final _filters = <String>[];
  int _inputCount = 0;
  bool _isCancelled = false;
  Process? _encoder;

  /// Frames being drawn while an earlier one is written.
  static const _ahead = 3;

  int get _height => job.width * 16 ~/ 9;

  void cancel() {
    _isCancelled = true;
    _encoder?.kill();
    for (final source in _sources.values) {
      source?.close();
    }
  }

  /// False when it was cancelled.
  Future<bool> run() async {
    final frames = (plan.duration * job.fps).round();
    final encoder = _encoder = await start(
      _encoderArguments(frames / job.fps),
      keepInput: true,
    );
    if (_isCancelled) encoder.kill();
    final errors = encoder.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    unawaited(encoder.stdout.drain<void>());
    try {
      await _writeFrames(encoder.stdin, frames);
      await encoder.stdin.close();
    } on IOException {
      // FFmpeg ended early; its exit code tells.
    } on ProgramException {
      encoder.kill();
      if (!_isCancelled) rethrow;
    } finally {
      for (final source in _sources.values) {
        source?.close();
      }
    }
    final code = await encoder.exitCode;
    if (_isCancelled) return false;
    if (code != 0) {
      throw ProgramException('ffmpeg failed: ${(await errors).trim()}');
    }
    return true;
  }

  Future<void> _writeFrames(IOSink sink, int frames) async {
    final size = ui.Size(job.width.toDouble(), _height.toDouble());
    final height = _height / job.width * sceneWidth;
    final waiting = Queue<Future<Uint8List>>();

    Future<void> writeNext() async {
      final bytes = await waiting.removeFirst();
      if (!_isCancelled) await sink.addStream(Stream.value(bytes));
    }

    try {
      for (var i = 0; i < frames && !_isCancelled; i++) {
        final position = i / job.fps;
        final layers = composeScene(plan, position, height);
        final pictures = <VideoSegment, ui.Image?>{
          for (final layer in layers)
            if (layer is PictureLayer)
              layer.segment: await _pictureOf(layer.segment, position),
        };
        _closeBefore(position);

        final recorder = ui.PictureRecorder();
        paintScene(
          ui.Canvas(recorder),
          size,
          layers,
          (layer) => pictures[layer.segment],
        );
        waiting.add(_read(recorder.endRecording()));
        if (waiting.length > _ahead) await writeNext();
        onProgress(i / frames * 0.98);
      }
      while (waiting.isNotEmpty) {
        await writeNext();
      }
    } finally {
      for (final frame in waiting) {
        frame.ignore();
      }
    }
  }

  Future<Uint8List> _read(ui.Picture picture) async {
    final image = await picture.toImage(job.width, _height);
    final bytes = await image.toByteData();
    picture.dispose();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  Future<ui.Image?> _pictureOf(VideoSegment segment, double position) async {
    if (!_sources.containsKey(segment)) {
      _sources[segment] = await _open(segment);
    }
    return _sources[segment]?.at(
      segment.clip!.mediaStart + position - segment.start,
    );
  }

  void _closeBefore(double position) {
    for (final MapEntry(key: segment, value: source) in _sources.entries) {
      if (segment.exit < position - 0.1) source?.close();
    }
  }

  Future<_Pictures?> _open(VideoSegment segment) async {
    final clip = segment.clip!;
    final item = _media(clip);
    final path = item?.path;
    if (path == null) return null;
    if (item!.kind == MediaKind.image) {
      final codec = await ui.instantiateImageCodec(
        await File(path).readAsBytes(),
        targetWidth: min(job.width * 2, 2400),
        allowUpscaling: false,
      );
      return _StillPicture((await codec.getNextFrame()).image);
    }
    final isFramed = clip.background != null;
    // The phone never gets wider than this part of the frame.
    final width = isFramed
        ? min(1300, (job.width * 0.76).ceil() ~/ 2 * 2)
        : job.width;
    final height = isFramed ? (width / 0.46).ceil() ~/ 2 * 2 : _height;
    final from = max(0.0, clip.mediaStart - segment.lead);
    final process = await start([
      ...['-v', 'error', '-ss', from.toStringAsFixed(4), '-i', path],
      '-vf',
      'fps=${job.fps},'
          'scale=$width:$height:force_original_aspect_ratio=increase'
          ':flags=${job.isDraft ? 'bilinear' : 'lanczos'},'
          'crop=$width:$height:(iw-ow)/2:0,format=rgba',
      ...['-an', '-f', 'rawvideo', 'pipe:1'],
    ]);
    return _Recording(process, width, height, from: from, fps: job.fps);
  }

  int _addInput(List<String> arguments) {
    _inputs.addAll(arguments);
    return _inputCount++;
  }

  MediaItem? _media(TimelineClip clip) =>
      job.media.where((item) => item.name == clip.mediaName).firstOrNull;

  String? _path(TimelineClip clip) => _media(clip)?.path;

  String _time(double seconds) => seconds.toStringAsFixed(4);

  List<String> _encoderArguments(double duration) {
    _addInput([
      ...['-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...['-s', '${job.width}x$_height', '-r', '${job.fps}', '-i', 'pipe:0'],
    ]);
    _filters.add(
      '[0:v]scale=out_color_matrix=bt709:out_range=tv,format=yuv420p[video]',
    );
    _addAudio(duration);
    return [
      ...['-v', 'error', '-y'],
      ..._inputs,
      ...['-filter_complex', _filters.join(';')],
      ...['-map', '[video]', '-map', '[audio]', '-t', _time(duration)],
      ...['-c:v', 'libx264'],
      ...job.isDraft
          ? ['-preset', 'ultrafast', '-crf', '28']
          : ['-preset', 'medium', '-crf', '17'],
      ...['-colorspace', 'bt709', '-color_primaries', 'bt709'],
      ...['-color_trc', 'bt709', '-color_range', 'tv'],
      ...['-c:a', 'aac', '-b:a', '192k', '-ar', '48000'],
      ...['-movflags', '+faststart', output],
    ];
  }

  Iterable<(double, TransitionKind, double)> _cuts() sync* {
    for (final segment in plan.segments) {
      if (segment.lead == 0) continue;
      final clip = job.clips
          .where(
            (clip) =>
                clip.track == TimelineTrack.transition &&
                clip.start < segment.start &&
                clip.end > segment.start,
          )
          .first;
      yield (segment.start, segment.transition!, clip.volume);
    }
  }

  /// The loudest moment of an effect is on the cut.
  String _placeEffect(
    String path,
    double cut,
    double volume,
    double duration,
    String label,
  ) {
    final input = _addInput(['-i', path]);
    final start = max(0.0, cut - transitionSoundPeak);
    _filters.add(
      '[$input:a]aformat=sample_rates=48000:channel_layouts=stereo,'
      'volume=${volume * transitionSoundGain},'
      'adelay=${(start * 1000).round()}:all=1,'
      'apad,atrim=duration=${_time(duration)}[$label]',
    );
    return '[$label]';
  }

  void _addAudio(double duration) {
    const format = 'aformat=sample_rates=48000:channel_layouts=stereo';
    _filters.add('anullsrc=r=48000:cl=stereo:d=${_time(duration)}[silence]');

    String place(TimelineClip clip, String label, {bool loops = false}) {
      final input = _addInput([
        if (loops) ...['-stream_loop', '-1'],
        '-i',
        _path(clip)!,
      ]);
      final length = min(clip.end, duration) - clip.start;
      final fade = loops ? min(1.5, length / 3) : 0.0;
      _filters.add(
        '[$input:a]$format,atrim=start=${_time(clip.mediaStart)}'
        ':duration=${_time(length)},asetpts=PTS-STARTPTS,'
        '${fade > 0 ? 'afade=t=out:st=${_time(length - fade)}:d=${_time(fade)},' : ''}'
        'volume=${clip.volume},'
        'adelay=${(clip.start * 1000).round()}:all=1,'
        'apad,atrim=duration=${_time(duration)}[$label]',
      );
      return '[$label]';
    }

    Iterable<TimelineClip> on(TimelineTrack track) => job.clips.where(
      (clip) =>
          clip.track == track && clip.start < duration && _path(clip) != null,
    );

    final voices = [
      for (final (i, clip) in on(TimelineTrack.narration).indexed)
        place(clip, 'n$i'),
    ];
    final songs = [
      for (final (i, clip) in on(TimelineTrack.music).indexed)
        place(clip, 'm$i', loops: true),
    ];
    String mix(List<String> inputs) =>
        '${inputs.join()}amix=inputs=${inputs.length}:normalize=0';

    final effects = [
      for (final (i, (cut, kind, volume)) in _cuts().indexed)
        if (job.sounds[kind] case final sound?)
          _placeEffect(sound, cut, volume, duration, 'e$i'),
    ];

    var parts = ['[silence]', ...effects];
    if (songs.isNotEmpty && voices.isNotEmpty) {
      // The music steps back while someone speaks.
      _filters
        ..add('${mix(voices)},asplit[voice][key]')
        ..add('${mix(songs)}[song]')
        ..add(
          '[song][key]sidechaincompress=threshold=0.02:ratio=5:attack=60'
          ':release=450[soft]',
        );
      parts = [...parts, '[voice]', '[soft]'];
    } else {
      parts = [...parts, ...voices, ...songs];
    }
    _filters.add('${mix(parts)},alimiter=limit=0.95:level=0[audio]');
  }
}

abstract interface class _Pictures {
  /// The picture at a second of the media.
  FutureOr<ui.Image?> at(double second);

  void close();
}

class _StillPicture implements _Pictures {
  _StillPicture(this._image);

  final ui.Image _image;

  @override
  ui.Image at(double second) => _image;

  @override
  void close() {}
}

/// Reads the frames of a recording in order. The first and the last picture
/// stay when it is too short.
class _Recording implements _Pictures {
  _Recording(
    this._process,
    this._width,
    this._height, {
    required this.from,
    required this.fps,
  }) : _chunks = StreamIterator(_process.stdout),
       _errors = _process.stderr
           .transform(const Utf8Decoder(allowMalformed: true))
           .join();

  final Process _process;
  final int _width;
  final int _height;
  final double from;
  final int fps;
  final StreamIterator<List<int>> _chunks;
  final Future<String> _errors;

  List<int> _rest = const [];
  ui.Image? _image;
  int _next = 0;
  bool _isOver = false;
  bool _isClosed = false;

  @override
  Future<ui.Image?> at(double second) async {
    final wanted = ((second - from) * fps).round();
    Uint8List? latest;
    while (!_isOver && _next <= max(0, wanted)) {
      final bytes = await _readFrame();
      if (bytes == null) {
        _isOver = true;
        break;
      }
      latest = bytes;
      _next++;
    }
    if (latest != null) {
      final decoded = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        latest,
        _width,
        _height,
        ui.PixelFormat.rgba8888,
        decoded.complete,
      );
      _image?.dispose();
      _image = await decoded.future;
    }
    if (_image == null && !_isClosed) {
      throw ProgramException('ffmpeg failed: ${(await _errors).trim()}');
    }
    return _image;
  }

  Future<Uint8List?> _readFrame() async {
    final frame = Uint8List(_width * _height * 4);
    var filled = 0;
    while (filled < frame.length) {
      if (_rest.isEmpty) {
        if (!await _chunks.moveNext()) return null;
        _rest = _chunks.current;
      }
      final count = min(_rest.length, frame.length - filled);
      frame.setRange(filled, filled + count, _rest);
      filled += count;
      _rest = _rest.sublist(count);
    }
    return frame;
  }

  @override
  void close() {
    _isOver = true;
    _isClosed = true;
    _process.kill();
    unawaited(_chunks.cancel());
  }
}
