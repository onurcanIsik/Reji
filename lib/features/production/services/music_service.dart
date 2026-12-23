import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/models/timeline.dart';
import 'i_music_service.dart';

class MusicService implements IMusicService {
  const MusicService();

  @override
  Future<void> compose(MusicMood mood, String output) async =>
      File(output).writeAsBytes(await compute(_compose, mood));

  @override
  Future<void> makeEffect(TransitionKind kind, String output) async =>
      File(output).writeAsBytes(await compute(_makeEffect, kind));
}

Uint8List _compose(MusicMood mood) => _Song(mood).write();

/// Four chords, twice. Notes that ring past the end go on at the start, so the
/// loop has no seam.
class _Song {
  _Song(this.mood) {
    final beat = 60 / _tempo;
    length = (beat * 4 * _bars * _rate).round();
    _left = Float64List(length);
    _right = Float64List(length);
    for (var bar = 0; bar < _bars; bar++) {
      _playBar(bar, bar * 4 * beat, beat);
    }
  }

  static const _rate = 44100;
  static const _bars = 8;

  final MusicMood mood;
  final _random = Random(7);
  late final int length;
  late final Float64List _left;
  late final Float64List _right;

  double get _tempo => switch (mood) {
    MusicMood.calm => 80,
    MusicMood.warm => 96,
    MusicMood.upbeat => 116,
  };

  /// MIDI notes, the bass first.
  List<List<int>> get _chords => switch (mood) {
    MusicMood.calm => const [
      [41, 60, 65, 69, 72],
      [36, 60, 64, 67, 74],
      [38, 60, 65, 69, 74],
      [34, 58, 62, 65, 72],
    ],
    MusicMood.warm => const [
      [36, 60, 64, 67, 71],
      [33, 60, 64, 69, 72],
      [41, 60, 65, 69, 72],
      [43, 59, 62, 67, 74],
    ],
    MusicMood.upbeat => const [
      [38, 62, 66, 69, 74],
      [45, 61, 64, 69, 76],
      [35, 62, 66, 71, 74],
      [43, 62, 67, 71, 74],
    ],
  };

  void _playBar(int bar, double at, double beat) {
    final [bass, ...notes] = _chords[bar % 4];
    for (final (i, note) in notes.indexed) {
      _pad(at, beat * 4, note, 0.045, (i - 1.5) * 0.35);
    }
    final bassBeats = mood == MusicMood.calm ? [0.0] : [0.0, 1.5, 2.0, 3.5];
    for (final (i, step) in bassBeats.indexed) {
      _pluck(at + step * beat, bass, i == 0 ? 0.24 : 0.15, 0, 0.9);
    }

    final step = mood == MusicMood.calm ? 1.0 : 0.5;
    const pattern = [0, 2, 1, 3, 2, 1, 3, 2];
    for (var i = 0; i * step < 4; i++) {
      // The second half climbs an octave to keep moving.
      final lift = bar >= 4 && i.isOdd ? 24 : 12;
      _pluck(
        at + i * step * beat,
        notes[pattern[i % 8]] + lift,
        i.isEven ? 0.085 : 0.06,
        i.isEven ? -0.4 : 0.4,
        0.45,
      );
    }
    if (mood == MusicMood.calm) return;
    for (var i = 0; i < 4; i++) {
      if (mood == MusicMood.upbeat || i.isEven) _kick(at + i * beat);
      _hat(at + (i + 0.5) * beat, 0.05);
      if (mood == MusicMood.upbeat && i.isOdd) _clap(at + i * beat);
    }
  }

  static double _pitch(int note) => 440 * pow(2, (note - 69) / 12).toDouble();

  void _add(
    double at,
    double seconds,
    double Function(double t) wave, [
    double pan = 0,
  ]) {
    final start = (at * _rate).round();
    final right = (pan + 1) / 2;
    for (var i = 0; i < seconds * _rate; i++) {
      final value = wave(i / _rate);
      final index = (start + i) % length;
      _left[index] += value * sqrt(1 - right);
      _right[index] += value * sqrt(right);
    }
  }

  void _pad(double at, double seconds, int note, double gain, double pan) {
    final f = 2 * pi * _pitch(note);
    const release = 0.9;
    _add(at, seconds + release, (t) {
      final rise = min(1.0, t / 0.5);
      final fall = t > seconds ? 1 - (t - seconds) / release : 1.0;
      final wobble = 0.0012 * sin(2 * pi * 0.4 * t);
      return gain *
          rise *
          fall *
          (sin(f * (t + wobble)) +
              0.5 * sin(f * 1.004 * t) +
              0.22 * sin(f * 2 * t) +
              0.08 * sin(f * 3 * t));
    }, pan);
  }

  void _pluck(double at, int note, double gain, double pan, double decay) {
    final f = 2 * pi * _pitch(note);
    _add(at, decay * 4, (t) {
      final attack = min(1.0, t / 0.004);
      return gain *
          attack *
          (sin(f * t) * exp(-t / decay) +
              0.4 * sin(f * 2 * t) * exp(-t / (decay * 0.5)) +
              0.15 * sin(f * 3 * t) * exp(-t / (decay * 0.25)));
    }, pan);
  }

  void _kick(double at) => _add(
    at,
    0.35,
    (t) =>
        0.42 *
        sin(2 * pi * (48 * t + 5.5 * (1 - exp(-t * 28)))) *
        exp(-t * 11) *
        min(1, t / 0.002),
  );

  void _hat(double at, double gain) {
    var last = 0.0;
    _add(at, 0.07, (t) {
      final noise = _random.nextDouble() * 2 - 1;
      final value = noise - last;
      last = noise;
      return gain * value * exp(-t * 70);
    }, 0.25);
  }

  void _clap(double at) {
    var smooth = 0.0;
    _add(at, 0.18, (t) {
      final noise = _random.nextDouble() * 2 - 1;
      smooth += (noise - smooth) * 0.35;
      return 0.16 * (noise - smooth) * exp(-t * 26);
    }, -0.1);
  }

  Uint8List write() {
    _addRoom();
    return _writeWav(_left, _right, level: 0.8);
  }

  /// Echoes that wrap around the loop, like in a large room.
  void _addRoom() {
    final (dryLeft, dryRight) = (
      Float64List.fromList(_left),
      Float64List.fromList(_right),
    );
    final random = Random(3);
    const echoes = 42;
    for (var i = 0; i < echoes; i++) {
      final seconds = 0.021 + 1.3 * pow(i / echoes, 1.5);
      final gain = 0.17 * exp(-seconds * 2.6) * (random.nextBool() ? 1 : -1);
      final left = ((seconds + random.nextDouble() * 0.013) * _rate).round();
      final right = ((seconds + random.nextDouble() * 0.013) * _rate).round();
      for (var n = 0; n < length; n++) {
        _left[(n + left) % length] += dryLeft[n] * gain;
        _right[(n + right) % length] += dryRight[n] * gain;
      }
    }
  }
}

Uint8List _makeEffect(TransitionKind kind) {
  const rate = _Song._rate;
  const seconds = 0.95;
  const peak = transitionSoundPeak;
  final length = (seconds * rate).round();
  final left = Float64List(length);
  final right = Float64List(length);
  final random = Random(11);
  final (low, high, body, side) = switch (kind) {
    TransitionKind.fade => (260.0, 900.0, 0.5, 0.0),
    TransitionKind.slide => (320.0, 2600.0, 0.8, 0.8),
    TransitionKind.push => (260.0, 2100.0, 0.8, 0.0),
    TransitionKind.zoom => (180.0, 3400.0, 1.0, 0.0),
    TransitionKind.flip => (500.0, 3000.0, 0.7, 0.5),
    TransitionKind.circle => (300.0, 1500.0, 0.4, 0.0),
  };

  var (band, bass) = (0.0, 0.0);
  for (var i = 0; i < length; i++) {
    final t = i / rate;
    // It swells to the cut and dies away faster.
    final envelope = t < peak
        ? pow(t / peak, 2.4).toDouble()
        : exp(-(t - peak) * 8.5);
    final sweep = t < peak ? t / peak : max(0.0, 1 - (t - peak) * 1.7);
    final cutoff = low * pow(high / low, sweep);
    final f = 2 * sin(pi * cutoff / rate);
    final noise = random.nextDouble() * 2 - 1;
    bass += f * band;
    band += f * (noise - bass - 0.75 * band);
    var value = band * envelope * body;
    if (kind == TransitionKind.zoom && t >= peak) {
      final hit = t - peak;
      value +=
          0.75 *
          sin(2 * pi * (52 * hit + 3.2 * (1 - exp(-hit * 24)))) *
          exp(-hit * 7);
    }
    if (kind == TransitionKind.circle) {
      final glide = 330 * t + 420 * t * t;
      value += 0.35 * sin(2 * pi * glide) * envelope;
    }
    final fade = min(1.0, (seconds - t) / 0.05);
    final pan = 0.5 + side * 0.45 * (1 - 2 * (t / seconds));
    left[i] = value * sqrt(pan) * fade;
    right[i] = value * sqrt(1 - pan) * fade;
  }
  return _writeWav(
    left,
    right,
    level: kind == TransitionKind.fade ? 0.35 : 0.8,
  );
}

Uint8List _writeWav(
  Float64List left,
  Float64List right, {
  required double level,
}) {
  const rate = _Song._rate;
  final length = left.length;
  var peak = 0.0001;
  for (var i = 0; i < length; i++) {
    peak = max(peak, max(left[i].abs(), right[i].abs()));
  }
  const header = 44;
  final size = length * 4;
  final data = ByteData(header + size);
  void text(int at, String value) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + size, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 2, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 4, Endian.little)
    ..setUint16(32, 4, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, size, Endian.little);
  final gain = level * 32767 / peak;
  for (var i = 0; i < length; i++) {
    data
      ..setInt16(header + i * 4, (left[i] * gain).round(), Endian.little)
      ..setInt16(header + i * 4 + 2, (right[i] * gain).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}
