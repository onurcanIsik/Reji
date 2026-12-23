/// How `reji-mcp` reaches the running app on this computer.
abstract final class Bridge {
  static const port = 47810;

  /// Browsers cannot send a custom header to another origin without asking
  /// first, so this keeps web pages out.
  static const header = 'x-reji-bridge';
  static const version = '1';

  static const callPath = '/call';
}

abstract final class BridgeTool {
  static const listProjects = 'list_projects';
  static const getProject = 'get_project';
  static const setStep = 'set_step';
  static const logActivity = 'log_activity';
  static const readMessages = 'read_messages';
  static const buildDemo = 'build_demo';
  static const recordScene = 'record_scene';
  static const getTimeline = 'get_timeline';
  static const addClip = 'add_clip';
  static const updateClip = 'update_clip';
  static const removeClip = 'remove_clip';
  static const addTransition = 'add_transition';
  static const addNarration = 'add_narration';
  static const addMusic = 'add_music';
  static const checkVideo = 'check_video';
  static const addShot = 'add_shot';
  static const removeShot = 'remove_shot';
}
