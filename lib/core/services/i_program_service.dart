import 'dart:io';

/// The message is the output of the program.
class ProgramException implements Exception {
  const ProgramException(this.message);

  final String message;
}

abstract interface class IProgramService {
  /// The environment for programs that Reji starts.
  Future<Map<String, String>> get environment;

  /// Full path of a command, or null when it is not installed.
  Future<String?> find(String command);

  Future<Process> start(
    String command,
    List<String> arguments, {
    bool keepInput = false,
    Map<String, String> variables = const {},
  });

  /// Returns the output, or throws a [ProgramException].
  Future<String> run(String command, List<String> arguments);
}
