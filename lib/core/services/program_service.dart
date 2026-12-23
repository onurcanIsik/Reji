import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'i_program_service.dart';

final programServiceProvider = Provider<IProgramService>(
  (_) => ProgramService(),
);

class ProgramService implements IProgramService {
  late final Future<String> _path = _findPath();

  @override
  Future<Map<String, String>> get environment async => {
    for (final MapEntry(:key, :value) in Platform.environment.entries)
      if (!key.startsWith('CLAUDECODE') && !key.startsWith('CLAUDE_CODE_'))
        key: value,
    'PATH': await _path,
    // CocoaPods fails without a UTF-8 locale.
    'LANG': 'en_US.UTF-8',
  };

  @override
  Future<String?> find(String command) async {
    for (final folder in (await _path).split(':')) {
      if (folder.isEmpty) continue;
      final file = p.join(folder, command);
      if (FileSystemEntity.isFileSync(file)) return file;
    }
    return null;
  }

  @override
  Future<Process> start(
    String command,
    List<String> arguments, {
    bool keepInput = false,
    Map<String, String> variables = const {},
  }) async {
    final program = await find(command);
    if (program == null) throw ProgramException('$command is not installed.');
    final process = await Process.start(
      program,
      arguments,
      environment: {...await environment, ...variables},
      includeParentEnvironment: false,
    );
    if (!keepInput) unawaited(process.stdin.close());
    return process;
  }

  @override
  Future<String> run(String command, List<String> arguments) async {
    final process = await start(command, arguments);
    const decoder = Utf8Decoder(allowMalformed: true);
    final (output, errors, code) = await (
      process.stdout.transform(decoder).join(),
      process.stderr.transform(decoder).join(),
      process.exitCode,
    ).wait;
    if (code != 0) throw ProgramException('$command failed: ${errors.trim()}');
    return output.trim();
  }

  /// Apps opened from Finder do not get the PATH of the user's shell.
  Future<String> _findPath() async {
    final env = Platform.environment;
    final home = env['HOME'] ?? '';
    return [
      await _shellPath(env['SHELL'] ?? '/bin/zsh'),
      '$home/.local/bin',
      '/opt/homebrew/bin',
      '/usr/local/bin',
      env['PATH'] ?? '/usr/bin:/bin:/usr/sbin:/sbin',
    ].where((path) => path.isNotEmpty).join(':');
  }

  Future<String> _shellPath(String shell) async {
    Process? process;
    try {
      process = await Process.start(shell, const [
        '-ilc',
        r'printf "\n%s" "$PATH"',
      ]);
      unawaited(process.stdin.close());
      unawaited(process.stderr.drain<void>());
      final output = await process.stdout
          .transform(systemEncoding.decoder)
          .join()
          .timeout(const Duration(seconds: 5));
      return output.split('\n').last;
    } on Exception {
      process?.kill();
      return '';
    }
  }
}
