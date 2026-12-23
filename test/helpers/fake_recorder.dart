import 'package:flutter_riverpod/misc.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/features/production/repo/production_provider.dart';
import 'package:reji/features/production/services/i_recorder_service.dart';

class FakeRecorder implements IRecorderService {
  final built = <int>[];
  final discarded = <int>[];
  String? error;

  Override get asOverride => recorderServiceProvider.overrideWithValue(this);

  void _check() {
    if (error case final message?) throw RecorderException(message);
  }

  @override
  Future<String> prepare(int projectId, String source) async {
    _check();
    return '/copy/$projectId';
  }

  @override
  Future<void> build(int projectId) async {
    _check();
    built.add(projectId);
  }

  @override
  Future<Recording> record(int projectId, String scene, String language) async {
    _check();
    return Recording(
      MediaItem(
        name: '$scene.mp4',
        kind: MediaKind.recording,
        path: '/clips/$scene.mp4',
        length: const Duration(milliseconds: 6500),
      ),
      '.reji/$scene.jpg',
    );
  }

  @override
  void stop(int projectId) {}

  @override
  Future<void> rest() async {}

  @override
  Future<void> discard(int projectId) async => discarded.add(projectId);
}
