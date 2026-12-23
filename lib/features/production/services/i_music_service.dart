import '../../../core/models/timeline.dart';

enum MusicMood { calm, warm, upbeat }

/// Composes music that nobody else owns.
/// Second of the loudest moment in a transition sound.
const transitionSoundPeak = 0.38;

/// How loud a transition is in the mix at full volume.
const transitionSoundGain = 0.4;

abstract interface class IMusicService {
  /// The sound of a transition.
  Future<void> makeEffect(TransitionKind kind, String output);

  /// Writes a loop.
  Future<void> compose(MusicMood mood, String output);
}
