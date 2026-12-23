/// 0:08
String shortTime(Duration value) =>
    '${value.inMinutes}:${_pad(value.inSeconds % 60)}';

/// 00:03.0
String timecode(double seconds) {
  final tenths = (seconds * 10).floor();
  return '${_pad(tenths ~/ 600)}:${_pad(tenths ~/ 10 % 60)}.${tenths % 10}';
}

/// 21:36
String clockTime(DateTime value) => '${_pad(value.hour)}:${_pad(value.minute)}';

String _pad(int value) => value.toString().padLeft(2, '0');
