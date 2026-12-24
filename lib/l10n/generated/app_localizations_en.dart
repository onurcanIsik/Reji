// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get projects => 'Projects';

  @override
  String get apps => 'My apps';

  @override
  String get settings => 'Settings';

  @override
  String get newVideo => 'New video';

  @override
  String get export => 'Export';

  @override
  String get project => 'Project';

  @override
  String get media => 'Media';

  @override
  String get language => 'Language';

  @override
  String get narration => 'Voiceover';

  @override
  String get ready => 'Ready';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get select => 'Select';

  @override
  String get change => 'Change';

  @override
  String get resume => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get cannotUndo => 'This cannot be undone.';

  @override
  String get send => 'Send';

  @override
  String get claudeReady => 'Claude Code is ready';

  @override
  String get claudeWorking => 'Claude is working';

  @override
  String get claudeChecking => 'Looking for Claude Code';

  @override
  String get storageFailed => 'The saved data could not be read.';

  @override
  String get claudeMissing => 'Claude Code is not installed';

  @override
  String get bridgeMissing => 'reji-mcp was not found';

  @override
  String get portTaken => 'The connection port is in use';

  @override
  String get noActivity => 'No activity yet';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String seconds(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString s';
  }

  @override
  String listEnd(String items, String last) {
    return '$items and $last';
  }

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get activityNow => 'Active just now';

  @override
  String activityMinutes(int minutes) {
    return 'Active $minutes min ago';
  }

  @override
  String activityHours(int hours) {
    return 'Active $hours h ago';
  }

  @override
  String get appsAddApp => 'Add app';

  @override
  String get appsProjectFolder => 'Project folder';

  @override
  String get appsBrand => 'Brand';

  @override
  String get appsVideoFont => 'Font';

  @override
  String get appsVideoFontNote =>
      'Used for the headlines of the store screenshots';

  @override
  String get appsTurkishSlogan => 'Turkish slogan';

  @override
  String get appsEnglishSlogan => 'English slogan';

  @override
  String get appsSloganHint => 'Claude suggests one';

  @override
  String get appsEmpty =>
      'No apps yet. Use Add app to choose a project folder.';

  @override
  String get appsNoMedia => 'No media yet.';

  @override
  String appsMakeVideo(String app) {
    return 'Make a video of $app';
  }

  @override
  String appsProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String appsDeleteNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The app and its $count projects are removed from Reji. The folder is not touched.',
      one: 'The app and its project are removed from Reji. The folder is not touched.',
      zero: 'The app is removed from Reji. Its folder is not touched.',
    );
    return '$_temp0';
  }

  @override
  String get editUndo => 'Undo';

  @override
  String get editAddMedia => 'Add media';

  @override
  String get editSplit => 'Split';

  @override
  String get editZoom => 'Zoom';

  @override
  String get editToStart => 'Go to start';

  @override
  String get editToEnd => 'Go to end';

  @override
  String get editPlay => 'Play';

  @override
  String get editPause => 'Pause';

  @override
  String get editSafeArea => 'Safe area';

  @override
  String get editDetails => 'Properties';

  @override
  String get editShortenHook => 'Shorten the hook';

  @override
  String get editShortenVideo => 'Shorten the video';

  @override
  String get editLowerMusic => 'Lower the music';

  @override
  String get editMessageHint => 'What should I change?';

  @override
  String get editNothingSelected => 'Select something on the timeline.';

  @override
  String get editClipLength => 'Length';

  @override
  String get editFramed => 'Phone frame';

  @override
  String get editMotion => 'Motion';

  @override
  String get editAutomatic => 'Automatic';

  @override
  String get editMediaStart => 'Starts at';

  @override
  String get editAccentNote => 'Put a word between *asterisks* to color it.';

  @override
  String get editTransitionSound => 'Sound';

  @override
  String get editSpeakAgain => 'Speak again';

  @override
  String get editSpeaking => 'Speaking…';

  @override
  String get editAddText => 'Text';

  @override
  String get editAddTransition => 'Transition';

  @override
  String get editAddSpeech => 'Voiceover';

  @override
  String get editNewText => 'New text';

  @override
  String get editSpeechTitle => 'Add voiceover';

  @override
  String get editSpeechNote => 'It is added at the playhead';

  @override
  String get editSpeechHint => 'What should it say?';

  @override
  String get editCloseGaps => 'Close gaps';

  @override
  String get editEmpty => 'The timeline is still empty.';

  @override
  String get editNoConversation =>
      'Tell Claude what you want and watch the edit happen here.';

  @override
  String get editAddingClip => 'Adding a clip';

  @override
  String get editAddingText => 'Adding a text';

  @override
  String get editAddingTransition => 'Adding a transition';

  @override
  String get editAddingVoice => 'Adding voiceover';

  @override
  String get editAddingMusic => 'Adding music';

  @override
  String get editAddToVideo => 'Add to video';

  @override
  String get editNotAdded => 'Some files could not be opened.';

  @override
  String get editUseOwnVoice => 'Use my own recording';

  @override
  String get editDraftVoiceNote =>
      'This voice is a draft. Apple does not allow the voices of macOS in shared or commercial videos. Before you share, install the natural voice in Settings and speak it again, or add your own recording.';

  @override
  String get editVolume => 'Volume';

  @override
  String get editMoving => 'Moving';

  @override
  String get editTrimming => 'Changing the length';

  @override
  String get editChanging => 'Changing';

  @override
  String get editDeleting => 'Deleting';

  @override
  String editCutSpeech(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'The last $secondsString seconds are cut off. Move the next voiceover later and drag the right edge of this clip.';
  }

  @override
  String editAbout(String message, String clip, String start, String end) {
    return '$message\n(Selected: $clip, $start - $end)';
  }

  @override
  String editShowTrack(String track) {
    return 'Turn on $track';
  }

  @override
  String editHideTrack(String track) {
    return 'Turn off $track';
  }

  @override
  String editSelected(String clip) {
    return 'Selected:  $clip';
  }

  @override
  String get exportBackToEditor => 'Back to editor';

  @override
  String get exportFileName => 'File name';

  @override
  String get exportResolution => 'Resolution';

  @override
  String get exportFrameRate => 'Frame rate';

  @override
  String get exportQueued => 'Waiting';

  @override
  String get exportDone => 'Ready';

  @override
  String get exportStop => 'Stop';

  @override
  String get exportShowInFinder => 'Show in Finder';

  @override
  String get exportShots => 'store';

  @override
  String get exportNothing =>
      'There is nothing to export. Prepare the video or the store screenshots first.';

  @override
  String get exportDraftVoice =>
      'There is a draft voice. Apple does not allow the voices of macOS in shared or commercial videos. If you want to share it, add your own recording or turn off the Voiceover track.';

  @override
  String get exportNoFolder => 'The output folder is not writable.';

  @override
  String exportShotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count store screenshots',
      one: '1 store screenshot',
    );
    return '$_temp0';
  }

  @override
  String exportFailed(String details) {
    return 'The video could not be made: $details';
  }

  @override
  String get homeAll => 'All';

  @override
  String get homeSearch => 'Search';

  @override
  String get homeEmpty => 'No videos yet. Start with New video.';

  @override
  String get homeDeleteNote =>
      'The project is removed from Reji. The app folder is not touched.';

  @override
  String get homeNoMatch => 'No matching projects.';

  @override
  String get modelReel => 'Reel';

  @override
  String get modelStoreShots => 'Store screenshots';

  @override
  String get modelReelAndShots => 'Reel + screenshots';

  @override
  String get modelVoice => 'With voice';

  @override
  String get modelTextOnly => 'Text only';

  @override
  String get modelFlutterProject => 'Flutter project';

  @override
  String get modelDraft => 'Draft';

  @override
  String get modelRecording => 'Recording';

  @override
  String get modelTrackVideo => 'Video';

  @override
  String get modelTrackText => 'Text';

  @override
  String get modelTrackTransition => 'Transition';

  @override
  String get modelTrackMusic => 'Music';

  @override
  String get modelRecordedByClaude => 'By Claude';

  @override
  String get modelImage => 'Image';

  @override
  String get modelAudio => 'Audio';

  @override
  String get modelDraftVoice => 'Draft voice';

  @override
  String get modelSpeech => 'Voiceover';

  @override
  String get modelFade => 'Fade';

  @override
  String get modelSlide => 'Slide';

  @override
  String get modelPush => 'Push up';

  @override
  String get modelZoomThrough => 'Zoom through';

  @override
  String get modelFlip => 'Flip';

  @override
  String get modelCircle => 'Circle';

  @override
  String get modelSlowZoom => 'Slow zoom';

  @override
  String get modelTilt => '3D turn';

  @override
  String get modelFloat => 'Float';

  @override
  String get modelRiseIn => 'Rise in';

  @override
  String get modelStill => 'Still';

  @override
  String get modelWordByWord => 'Word by word';

  @override
  String get modelPop => 'Pop';

  @override
  String get modelTypewriter => 'Typewriter';

  @override
  String modelFlutterProjectOn(String platforms) {
    return 'Flutter project, $platforms';
  }

  @override
  String modelFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String get newVideoNote =>
      'Claude does the script, recording, voice and editing.';

  @override
  String get newVideoStart => 'Start';

  @override
  String get newVideoPickFolder => 'Choose folder';

  @override
  String get newVideoOutput => 'What to make';

  @override
  String get newVideoGuidance => 'Guidance (optional)';

  @override
  String get newVideoGuidanceHint =>
      'For example: highlight group chat, keep it under 15 seconds';

  @override
  String get newVideoNoFolder => 'No folder chosen';

  @override
  String get newVideoPickFolderHint => 'Choose the folder of your app.';

  @override
  String get newVideoRecognized => 'Recognized';

  @override
  String get newVideoUnreadableFolder => 'The folder could not be read.';

  @override
  String get newVideoMissingFolder =>
      'The app\'s folder was not found. Choose it again in My apps.';

  @override
  String get newVideoNotFlutter =>
      'There is no Flutter project in this folder.';

  @override
  String newVideoTitle(String app) {
    return '$app promo';
  }

  @override
  String get productionStop => 'Stop';

  @override
  String get productionOpenInEditor => 'Open in editor';

  @override
  String get productionStopped => 'Stopped';

  @override
  String get productionMessageHint => 'Write to Claude';

  @override
  String get productionYou => 'you';

  @override
  String get productionInspect => 'Study the project';

  @override
  String get productionScript => 'Write the script';

  @override
  String get productionRecord => 'Record';

  @override
  String get productionVoice => 'Voiceover';

  @override
  String get productionEdit => 'Edit';

  @override
  String get productionReview => 'Check';

  @override
  String get productionWaiting => 'Waiting';

  @override
  String get productionWorking => 'Claude is working';

  @override
  String get productionYourTurn => 'Claude is waiting for you';

  @override
  String get productionNotInstalled =>
      'Claude Code or reji-mcp was not found. See Troubleshooting in the README.';

  @override
  String get productionNotLoggedIn =>
      'Claude Code is not signed in. Run claude once in a terminal and sign in.';

  @override
  String get productionNoBridge =>
      'Claude could not connect to Reji. Reopen Reji and send your message again.';

  @override
  String get productionContinuePrompt =>
      'Continue where you left off. First look at my latest messages with get_project.';

  @override
  String get productionThinking => 'Thinking about the next step';

  @override
  String get productionTimeline => 'Editing the timeline';

  @override
  String get productionVoicing => 'Making the voiceover';

  @override
  String get productionMusic => 'Composing music';

  @override
  String get productionChecking => 'Watching and checking the video';

  @override
  String productionShot(String name) {
    return 'Store screenshot: $name';
  }

  @override
  String get productionBuilding => 'Building the app';

  @override
  String get productionBuilt => 'Built the app';

  @override
  String productionReading(String file) {
    return 'Reading $file';
  }

  @override
  String productionHasRead(String file) {
    return 'Read $file';
  }

  @override
  String productionSearching(String text) {
    return 'Searching the code: $text';
  }

  @override
  String productionSearched(String text) {
    return 'Searched the code: $text';
  }

  @override
  String productionWriting(String file) {
    return 'Writing $file';
  }

  @override
  String productionWrote(String file) {
    return 'Wrote $file';
  }

  @override
  String productionRecording(String scene) {
    return 'Recording $scene';
  }

  @override
  String productionRecorded(String scene) {
    return 'Recorded $scene';
  }

  @override
  String productionStartPrompt(String title, int id) {
    return 'Make the video \"$title\" in Reji (project_id: $id). If it was started before, continue where it stopped.';
  }

  @override
  String get productionClaudeStopped => 'Claude stopped unexpectedly.';

  @override
  String productionClaudeStoppedWith(String details) {
    return 'Claude stopped: $details';
  }

  @override
  String get settingsConnection => 'Claude connection';

  @override
  String get settingsPrivacy =>
      'The code and frames it reads go to Claude. Videos stay on your Mac.';

  @override
  String get settingsTerminalNote => 'To use it from a terminal too';

  @override
  String get settingsPermissions => 'Claude\'s permissions';

  @override
  String get settingsReadCode => 'Read the project code';

  @override
  String get settingsReadCodeNote =>
      'Reads a copy and never touches your own code';

  @override
  String get settingsUseSimulator => 'Open and use the app in the simulator';

  @override
  String get settingsUseSimulatorNote => 'When off, you add the recordings';

  @override
  String get settingsSkipScriptReview => 'Record without showing me the script';

  @override
  String get settingsSkipScriptReviewNote =>
      'When off, you approve the script first';

  @override
  String get settingsTools => 'Tools';

  @override
  String get settingsChecking => 'Checking';

  @override
  String get settingsNotInstalled => 'Not installed';

  @override
  String get settingsSimulator => 'iOS simulator';

  @override
  String get settingsSimulatorPurpose => 'Recordings and screenshots';

  @override
  String get settingsFlutterPurpose => 'Building and using the copy of the app';

  @override
  String get settingsFfmpegPurpose => 'Joining and rendering';

  @override
  String get settingsVoiceover => 'Voiceover';

  @override
  String get settingsNaturalVoiceNote =>
      'Close to a human voice. Runs on your Mac and may be published';

  @override
  String get settingsMacVoiceNote =>
      'For drafts only. Apple does not allow these voices in shared videos';

  @override
  String get settingsVoiceOffNote => 'Videos have only text and music';

  @override
  String get settingsNaturalVoice => 'Natural voice';

  @override
  String get settingsMacVoice => 'Mac voice (draft)';

  @override
  String get settingsCharacter => 'Speaker';

  @override
  String get settingsCharacterNote => 'The same person speaks in every video';

  @override
  String get settingsDefne => 'Defne, warm';

  @override
  String get settingsMert => 'Mert, confident';

  @override
  String get settingsDerya => 'Derya, energetic';

  @override
  String get settingsKaan => 'Kaan, calm';

  @override
  String get settingsListen => 'Listen';

  @override
  String get settingsPreparing => 'Preparing';

  @override
  String get settingsVoiceModel => 'Voice model';

  @override
  String get settingsVoiceModelNote =>
      'VoxCPM2, Apache 2.0. Downloaded once, then works offline';

  @override
  String get settingsNeedsUv => 'First run \"brew install uv\" in a terminal';

  @override
  String get settingsNeedsAppleSilicon => 'Needs a Mac with Apple silicon';

  @override
  String get settingsDownload => 'Download (3.2 GB)';

  @override
  String get settingsVoiceOff => 'Off';

  @override
  String get settingsOutputFolder => 'Output folder';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsInterfaceLanguage => 'Interface language';

  @override
  String get settingsLicense => 'Source available, MIT + Commons Clause';

  @override
  String get settingsOpenGithub => 'Open on GitHub';

  @override
  String get settingsVoiceIsOff =>
      'The voiceover is off. You can turn it on in Settings.';

  @override
  String get settingsVoiceUnreadable => 'The sound file could not be read.';

  @override
  String settingsDownloading(int percent) {
    return 'Downloading, $percent%';
  }

  @override
  String settingsVoiceFailed(String details) {
    return 'The voice could not be made: $details';
  }

  @override
  String get settingsSystemLanguage => 'System language';

  @override
  String get shotsTitle => 'Store screenshots';

  @override
  String get shotsNew => 'New screenshots';

  @override
  String get shotsNewNote =>
      'Claude takes the pictures and designs the screenshots.';

  @override
  String get shotsNewHint =>
      'For example: highlight group chat, use dark colors';

  @override
  String get shotsNoProjects =>
      'No screenshots yet. Start with New screenshots.';

  @override
  String shotsProjectTitle(String app) {
    return '$app screenshots';
  }

  @override
  String shotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count screenshots',
      one: '1 screenshot',
      zero: 'no screenshots yet',
    );
    return '$_temp0';
  }

  @override
  String get shotsText => 'Text';

  @override
  String get shotsPhone => 'Phone';

  @override
  String get shotsImage => 'Image';

  @override
  String get shotsLayoutTop => 'Text above';

  @override
  String get shotsLayoutBottom => 'Text below';

  @override
  String get shotsLayoutTilted => '3D phone';

  @override
  String get shotsLayoutClose => 'Close-up';

  @override
  String get shotsLayoutDuo => 'Two phones';

  @override
  String get shotsNewTitle => 'Write your headline';

  @override
  String get shotsNewText => 'Write your text here';

  @override
  String get shotsAdd => 'Add screenshot';

  @override
  String get shotsDuplicate => 'Duplicate';

  @override
  String get shotsMoveUp => 'Bring forward';

  @override
  String get shotsMoveDown => 'Send backward';

  @override
  String get shotsMoveLeft => 'Move up';

  @override
  String get shotsMoveRight => 'Move down';

  @override
  String get shotsCopyLanguage => 'Copy to the other language';

  @override
  String get shotsExportOne => 'Export this';

  @override
  String get shotsExportAll => 'Export all';

  @override
  String get shotsExporting => 'Exporting';

  @override
  String get shotsEmpty =>
      'No screenshots yet. Add one yourself or write \"prepare the store screenshots\" to Claude.';

  @override
  String get shotsLayers => 'Layers';

  @override
  String get shotsBackground => 'Background';

  @override
  String get shotsPalettes => 'Palette';

  @override
  String get shotsLayout => 'Layout';

  @override
  String get shotsApplyLayout => 'Your texts stay, the arrangement changes';

  @override
  String get shotsColor => 'Color';

  @override
  String get shotsColor2 => 'Second color';

  @override
  String get shotsAngle => 'Direction';

  @override
  String get shotsGlow => 'Soft glow';

  @override
  String get shotsApplyToAll => 'Apply to all screenshots';

  @override
  String get shotsFont => 'Font';

  @override
  String get shotsFontSize => 'Size';

  @override
  String get shotsWeight => 'Weight';

  @override
  String get shotsAlign => 'Alignment';

  @override
  String get shotsLeft => 'Left';

  @override
  String get shotsCenter => 'Center';

  @override
  String get shotsRight => 'Right';

  @override
  String get shotsOwnImage => 'Your own image';

  @override
  String get shotsBoxWidth => 'Box width';

  @override
  String get shotsLineHeight => 'Line height';

  @override
  String get shotsOpacity => 'Opacity';

  @override
  String get shotsTurn => 'Rotate';

  @override
  String get shotsTilt => '3D tilt';

  @override
  String get shotsFrame => 'Phone frame';

  @override
  String get shotsFrameColor => 'Frame color';

  @override
  String get shotsSource => 'Screen';

  @override
  String get shotsMoment => 'Video moment';

  @override
  String get shotsPickImage => 'Choose from computer';

  @override
  String get shotsCorners => 'Corner radius';

  @override
  String get shotsAddFont => 'Add font';

  @override
  String get shotsBadFont => 'This font could not be opened.';

  @override
  String get shotsBadImage => 'This image could not be opened.';

  @override
  String get shotsNone => 'Choose';

  @override
  String get shotsRegular => 'Regular';

  @override
  String get shotsMedium => 'Medium';

  @override
  String get shotsSemiBold => 'Semibold';

  @override
  String get shotsBold => 'Bold';

  @override
  String get shotsExtraBold => 'Extra bold';

  @override
  String get shotsNothingSelected => 'Click a text, phone or image to edit it.';

  @override
  String get shotsClaudeHint =>
      'Write to Claude: shorten the headline, change the colors…';

  @override
  String shotsAbout(String message, String id) {
    return '$message\n(Open store screenshot: $id)';
  }

  @override
  String shotsExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count screenshots exported',
      one: '1 screenshot exported',
    );
    return '$_temp0';
  }

  @override
  String shotsFailed(String details) {
    return 'The screenshot could not be exported: $details';
  }
}
