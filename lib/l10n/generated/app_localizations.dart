import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// The name of this language in itself, shown in the settings.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @apps.
  ///
  /// In en, this message translates to:
  /// **'My apps'**
  String get apps;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @newVideo.
  ///
  /// In en, this message translates to:
  /// **'New video'**
  String get newVideo;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @narration.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get narration;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resume;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @claudeReady.
  ///
  /// In en, this message translates to:
  /// **'Claude Code is ready'**
  String get claudeReady;

  /// No description provided for @claudeWorking.
  ///
  /// In en, this message translates to:
  /// **'Claude is working'**
  String get claudeWorking;

  /// No description provided for @claudeChecking.
  ///
  /// In en, this message translates to:
  /// **'Looking for Claude Code'**
  String get claudeChecking;

  /// No description provided for @storageFailed.
  ///
  /// In en, this message translates to:
  /// **'The saved data could not be read.'**
  String get storageFailed;

  /// No description provided for @claudeMissing.
  ///
  /// In en, this message translates to:
  /// **'Claude Code is not installed'**
  String get claudeMissing;

  /// No description provided for @bridgeMissing.
  ///
  /// In en, this message translates to:
  /// **'reji-mcp was not found'**
  String get bridgeMissing;

  /// No description provided for @portTaken.
  ///
  /// In en, this message translates to:
  /// **'The connection port is in use'**
  String get portTaken;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get noActivity;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String seconds(double value);

  /// Joins the last item of a list: "iOS, macOS and Android".
  ///
  /// In en, this message translates to:
  /// **'{items} and {last}'**
  String listEnd(String items, String last);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// No description provided for @activityNow.
  ///
  /// In en, this message translates to:
  /// **'Active just now'**
  String get activityNow;

  /// No description provided for @activityMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active {minutes} min ago'**
  String activityMinutes(int minutes);

  /// No description provided for @activityHours.
  ///
  /// In en, this message translates to:
  /// **'Active {hours} h ago'**
  String activityHours(int hours);

  /// No description provided for @appsAddApp.
  ///
  /// In en, this message translates to:
  /// **'Add app'**
  String get appsAddApp;

  /// No description provided for @appsProjectFolder.
  ///
  /// In en, this message translates to:
  /// **'Project folder'**
  String get appsProjectFolder;

  /// No description provided for @appsBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get appsBrand;

  /// No description provided for @appsVideoFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get appsVideoFont;

  /// No description provided for @appsVideoFontNote.
  ///
  /// In en, this message translates to:
  /// **'Used for the headlines of the store screenshots'**
  String get appsVideoFontNote;

  /// No description provided for @appsTurkishSlogan.
  ///
  /// In en, this message translates to:
  /// **'Turkish slogan'**
  String get appsTurkishSlogan;

  /// No description provided for @appsEnglishSlogan.
  ///
  /// In en, this message translates to:
  /// **'English slogan'**
  String get appsEnglishSlogan;

  /// No description provided for @appsSloganHint.
  ///
  /// In en, this message translates to:
  /// **'Claude suggests one'**
  String get appsSloganHint;

  /// No description provided for @appsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No apps yet. Use Add app to choose a project folder.'**
  String get appsEmpty;

  /// No description provided for @appsNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No media yet.'**
  String get appsNoMedia;

  /// No description provided for @appsMakeVideo.
  ///
  /// In en, this message translates to:
  /// **'Make a video of {app}'**
  String appsMakeVideo(String app);

  /// No description provided for @appsProjectCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 project} other{{count} projects}}'**
  String appsProjectCount(int count);

  /// No description provided for @appsDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The app is removed from Reji. Its folder is not touched.} =1{The app and its project are removed from Reji. The folder is not touched.} other{The app and its {count} projects are removed from Reji. The folder is not touched.}}'**
  String appsDeleteNote(int count);

  /// No description provided for @editUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editUndo;

  /// No description provided for @editAddMedia.
  ///
  /// In en, this message translates to:
  /// **'Add media'**
  String get editAddMedia;

  /// No description provided for @editSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get editSplit;

  /// No description provided for @editZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get editZoom;

  /// No description provided for @editToStart.
  ///
  /// In en, this message translates to:
  /// **'Go to start'**
  String get editToStart;

  /// No description provided for @editToEnd.
  ///
  /// In en, this message translates to:
  /// **'Go to end'**
  String get editToEnd;

  /// No description provided for @editPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get editPlay;

  /// No description provided for @editPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get editPause;

  /// No description provided for @editSafeArea.
  ///
  /// In en, this message translates to:
  /// **'Safe area'**
  String get editSafeArea;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get editDetails;

  /// No description provided for @editShortenHook.
  ///
  /// In en, this message translates to:
  /// **'Shorten the hook'**
  String get editShortenHook;

  /// No description provided for @editShortenVideo.
  ///
  /// In en, this message translates to:
  /// **'Shorten the video'**
  String get editShortenVideo;

  /// No description provided for @editLowerMusic.
  ///
  /// In en, this message translates to:
  /// **'Lower the music'**
  String get editLowerMusic;

  /// No description provided for @editMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What should I change?'**
  String get editMessageHint;

  /// No description provided for @editNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Select something on the timeline.'**
  String get editNothingSelected;

  /// No description provided for @editClipLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get editClipLength;

  /// No description provided for @editFramed.
  ///
  /// In en, this message translates to:
  /// **'Phone frame'**
  String get editFramed;

  /// No description provided for @editMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get editMotion;

  /// No description provided for @editAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get editAutomatic;

  /// No description provided for @editMediaStart.
  ///
  /// In en, this message translates to:
  /// **'Starts at'**
  String get editMediaStart;

  /// No description provided for @editAccentNote.
  ///
  /// In en, this message translates to:
  /// **'Put a word between *asterisks* to color it.'**
  String get editAccentNote;

  /// No description provided for @editTransitionSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get editTransitionSound;

  /// No description provided for @editSpeakAgain.
  ///
  /// In en, this message translates to:
  /// **'Speak again'**
  String get editSpeakAgain;

  /// No description provided for @editSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking…'**
  String get editSpeaking;

  /// No description provided for @editAddText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get editAddText;

  /// No description provided for @editAddTransition.
  ///
  /// In en, this message translates to:
  /// **'Transition'**
  String get editAddTransition;

  /// No description provided for @editAddSpeech.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get editAddSpeech;

  /// No description provided for @editNewText.
  ///
  /// In en, this message translates to:
  /// **'New text'**
  String get editNewText;

  /// No description provided for @editSpeechTitle.
  ///
  /// In en, this message translates to:
  /// **'Add voiceover'**
  String get editSpeechTitle;

  /// No description provided for @editSpeechNote.
  ///
  /// In en, this message translates to:
  /// **'It is added at the playhead'**
  String get editSpeechNote;

  /// No description provided for @editSpeechHint.
  ///
  /// In en, this message translates to:
  /// **'What should it say?'**
  String get editSpeechHint;

  /// No description provided for @editCloseGaps.
  ///
  /// In en, this message translates to:
  /// **'Close gaps'**
  String get editCloseGaps;

  /// No description provided for @editEmpty.
  ///
  /// In en, this message translates to:
  /// **'The timeline is still empty.'**
  String get editEmpty;

  /// No description provided for @editNoConversation.
  ///
  /// In en, this message translates to:
  /// **'Tell Claude what you want and watch the edit happen here.'**
  String get editNoConversation;

  /// No description provided for @editAddingClip.
  ///
  /// In en, this message translates to:
  /// **'Adding a clip'**
  String get editAddingClip;

  /// No description provided for @editAddingText.
  ///
  /// In en, this message translates to:
  /// **'Adding a text'**
  String get editAddingText;

  /// No description provided for @editAddingTransition.
  ///
  /// In en, this message translates to:
  /// **'Adding a transition'**
  String get editAddingTransition;

  /// No description provided for @editAddingVoice.
  ///
  /// In en, this message translates to:
  /// **'Adding voiceover'**
  String get editAddingVoice;

  /// No description provided for @editAddingMusic.
  ///
  /// In en, this message translates to:
  /// **'Adding music'**
  String get editAddingMusic;

  /// No description provided for @editAddToVideo.
  ///
  /// In en, this message translates to:
  /// **'Add to video'**
  String get editAddToVideo;

  /// No description provided for @editNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Some files could not be opened.'**
  String get editNotAdded;

  /// No description provided for @editUseOwnVoice.
  ///
  /// In en, this message translates to:
  /// **'Use my own recording'**
  String get editUseOwnVoice;

  /// No description provided for @editDraftVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'This voice is a draft. Apple does not allow the voices of macOS in shared or commercial videos. Before you share, install the natural voice in Settings and speak it again, or add your own recording.'**
  String get editDraftVoiceNote;

  /// No description provided for @editVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get editVolume;

  /// No description provided for @editMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get editMoving;

  /// No description provided for @editTrimming.
  ///
  /// In en, this message translates to:
  /// **'Changing the length'**
  String get editTrimming;

  /// No description provided for @editChanging.
  ///
  /// In en, this message translates to:
  /// **'Changing'**
  String get editChanging;

  /// No description provided for @editDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get editDeleting;

  /// No description provided for @editCutSpeech.
  ///
  /// In en, this message translates to:
  /// **'The last {seconds} seconds are cut off. Move the next voiceover later and drag the right edge of this clip.'**
  String editCutSpeech(double seconds);

  /// Sent to Claude. Tells it which clip the message is about.
  ///
  /// In en, this message translates to:
  /// **'{message}\n(Selected: {clip}, {start} - {end})'**
  String editAbout(String message, String clip, String start, String end);

  /// No description provided for @editShowTrack.
  ///
  /// In en, this message translates to:
  /// **'Turn on {track}'**
  String editShowTrack(String track);

  /// No description provided for @editHideTrack.
  ///
  /// In en, this message translates to:
  /// **'Turn off {track}'**
  String editHideTrack(String track);

  /// No description provided for @editSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected:  {clip}'**
  String editSelected(String clip);

  /// No description provided for @exportBackToEditor.
  ///
  /// In en, this message translates to:
  /// **'Back to editor'**
  String get exportBackToEditor;

  /// No description provided for @exportFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get exportFileName;

  /// No description provided for @exportResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get exportResolution;

  /// No description provided for @exportFrameRate.
  ///
  /// In en, this message translates to:
  /// **'Frame rate'**
  String get exportFrameRate;

  /// No description provided for @exportQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get exportQueued;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get exportDone;

  /// No description provided for @exportStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get exportStop;

  /// No description provided for @exportShowInFinder.
  ///
  /// In en, this message translates to:
  /// **'Show in Finder'**
  String get exportShowInFinder;

  /// Part of a folder name: lowercase letters without spaces.
  ///
  /// In en, this message translates to:
  /// **'store'**
  String get exportShots;

  /// No description provided for @exportNothing.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to export. Prepare the video or the store screenshots first.'**
  String get exportNothing;

  /// No description provided for @exportDraftVoice.
  ///
  /// In en, this message translates to:
  /// **'There is a draft voice. Apple does not allow the voices of macOS in shared or commercial videos. If you want to share it, add your own recording or turn off the Voiceover track.'**
  String get exportDraftVoice;

  /// No description provided for @exportNoFolder.
  ///
  /// In en, this message translates to:
  /// **'The output folder is not writable.'**
  String get exportNoFolder;

  /// No description provided for @exportShotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 store screenshot} other{{count} store screenshots}}'**
  String exportShotCount(int count);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be made: {details}'**
  String exportFailed(String details);

  /// No description provided for @homeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeAll;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos yet. Start with New video.'**
  String get homeEmpty;

  /// No description provided for @homeDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'The project is removed from Reji. The app folder is not touched.'**
  String get homeDeleteNote;

  /// No description provided for @homeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching projects.'**
  String get homeNoMatch;

  /// No description provided for @modelReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get modelReel;

  /// No description provided for @modelStoreShots.
  ///
  /// In en, this message translates to:
  /// **'Store screenshots'**
  String get modelStoreShots;

  /// No description provided for @modelReelAndShots.
  ///
  /// In en, this message translates to:
  /// **'Reel + screenshots'**
  String get modelReelAndShots;

  /// No description provided for @modelVoice.
  ///
  /// In en, this message translates to:
  /// **'With voice'**
  String get modelVoice;

  /// No description provided for @modelTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get modelTextOnly;

  /// No description provided for @modelFlutterProject.
  ///
  /// In en, this message translates to:
  /// **'Flutter project'**
  String get modelFlutterProject;

  /// No description provided for @modelDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get modelDraft;

  /// No description provided for @modelRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get modelRecording;

  /// No description provided for @modelTrackVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get modelTrackVideo;

  /// No description provided for @modelTrackText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get modelTrackText;

  /// No description provided for @modelTrackTransition.
  ///
  /// In en, this message translates to:
  /// **'Transition'**
  String get modelTrackTransition;

  /// No description provided for @modelTrackMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get modelTrackMusic;

  /// No description provided for @modelRecordedByClaude.
  ///
  /// In en, this message translates to:
  /// **'By Claude'**
  String get modelRecordedByClaude;

  /// No description provided for @modelImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get modelImage;

  /// No description provided for @modelAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get modelAudio;

  /// No description provided for @modelDraftVoice.
  ///
  /// In en, this message translates to:
  /// **'Draft voice'**
  String get modelDraftVoice;

  /// No description provided for @modelSpeech.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get modelSpeech;

  /// No description provided for @modelFade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get modelFade;

  /// No description provided for @modelSlide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get modelSlide;

  /// No description provided for @modelPush.
  ///
  /// In en, this message translates to:
  /// **'Push up'**
  String get modelPush;

  /// No description provided for @modelZoomThrough.
  ///
  /// In en, this message translates to:
  /// **'Zoom through'**
  String get modelZoomThrough;

  /// No description provided for @modelFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get modelFlip;

  /// No description provided for @modelCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get modelCircle;

  /// No description provided for @modelSlowZoom.
  ///
  /// In en, this message translates to:
  /// **'Slow zoom'**
  String get modelSlowZoom;

  /// No description provided for @modelTilt.
  ///
  /// In en, this message translates to:
  /// **'3D turn'**
  String get modelTilt;

  /// No description provided for @modelFloat.
  ///
  /// In en, this message translates to:
  /// **'Float'**
  String get modelFloat;

  /// No description provided for @modelRiseIn.
  ///
  /// In en, this message translates to:
  /// **'Rise in'**
  String get modelRiseIn;

  /// No description provided for @modelStill.
  ///
  /// In en, this message translates to:
  /// **'Still'**
  String get modelStill;

  /// No description provided for @modelWordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get modelWordByWord;

  /// No description provided for @modelPop.
  ///
  /// In en, this message translates to:
  /// **'Pop'**
  String get modelPop;

  /// No description provided for @modelTypewriter.
  ///
  /// In en, this message translates to:
  /// **'Typewriter'**
  String get modelTypewriter;

  /// No description provided for @modelFlutterProjectOn.
  ///
  /// In en, this message translates to:
  /// **'Flutter project, {platforms}'**
  String modelFlutterProjectOn(String platforms);

  /// No description provided for @modelFrameCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String modelFrameCount(int count);

  /// No description provided for @newVideoNote.
  ///
  /// In en, this message translates to:
  /// **'Claude does the script, recording, voice and editing.'**
  String get newVideoNote;

  /// No description provided for @newVideoStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get newVideoStart;

  /// No description provided for @newVideoPickFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get newVideoPickFolder;

  /// No description provided for @newVideoOutput.
  ///
  /// In en, this message translates to:
  /// **'What to make'**
  String get newVideoOutput;

  /// No description provided for @newVideoGuidance.
  ///
  /// In en, this message translates to:
  /// **'Guidance (optional)'**
  String get newVideoGuidance;

  /// No description provided for @newVideoGuidanceHint.
  ///
  /// In en, this message translates to:
  /// **'For example: highlight group chat, keep it under 15 seconds'**
  String get newVideoGuidanceHint;

  /// No description provided for @newVideoNoFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder chosen'**
  String get newVideoNoFolder;

  /// No description provided for @newVideoPickFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the folder of your app.'**
  String get newVideoPickFolderHint;

  /// No description provided for @newVideoRecognized.
  ///
  /// In en, this message translates to:
  /// **'Recognized'**
  String get newVideoRecognized;

  /// No description provided for @newVideoUnreadableFolder.
  ///
  /// In en, this message translates to:
  /// **'The folder could not be read.'**
  String get newVideoUnreadableFolder;

  /// No description provided for @newVideoMissingFolder.
  ///
  /// In en, this message translates to:
  /// **'The app\'s folder was not found. Choose it again in My apps.'**
  String get newVideoMissingFolder;

  /// No description provided for @newVideoNotFlutter.
  ///
  /// In en, this message translates to:
  /// **'There is no Flutter project in this folder.'**
  String get newVideoNotFlutter;

  /// No description provided for @newVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} promo'**
  String newVideoTitle(String app);

  /// No description provided for @productionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get productionStop;

  /// No description provided for @productionOpenInEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in editor'**
  String get productionOpenInEditor;

  /// No description provided for @productionStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get productionStopped;

  /// No description provided for @productionMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write to Claude'**
  String get productionMessageHint;

  /// Marks messages that the user wrote.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get productionYou;

  /// No description provided for @productionInspect.
  ///
  /// In en, this message translates to:
  /// **'Study the project'**
  String get productionInspect;

  /// No description provided for @productionScript.
  ///
  /// In en, this message translates to:
  /// **'Write the script'**
  String get productionScript;

  /// No description provided for @productionRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get productionRecord;

  /// No description provided for @productionVoice.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get productionVoice;

  /// No description provided for @productionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get productionEdit;

  /// No description provided for @productionReview.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get productionReview;

  /// No description provided for @productionWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get productionWaiting;

  /// No description provided for @productionWorking.
  ///
  /// In en, this message translates to:
  /// **'Claude is working'**
  String get productionWorking;

  /// No description provided for @productionYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Claude is waiting for you'**
  String get productionYourTurn;

  /// No description provided for @productionNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Claude Code or reji-mcp was not found. See Troubleshooting in the README.'**
  String get productionNotInstalled;

  /// No description provided for @productionNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Claude Code is not signed in. Run claude once in a terminal and sign in.'**
  String get productionNotLoggedIn;

  /// No description provided for @productionNoBridge.
  ///
  /// In en, this message translates to:
  /// **'Claude could not connect to Reji. Reopen Reji and send your message again.'**
  String get productionNoBridge;

  /// Sent to Claude.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off. First look at my latest messages with get_project.'**
  String get productionContinuePrompt;

  /// No description provided for @productionThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking about the next step'**
  String get productionThinking;

  /// No description provided for @productionTimeline.
  ///
  /// In en, this message translates to:
  /// **'Editing the timeline'**
  String get productionTimeline;

  /// No description provided for @productionVoicing.
  ///
  /// In en, this message translates to:
  /// **'Making the voiceover'**
  String get productionVoicing;

  /// No description provided for @productionMusic.
  ///
  /// In en, this message translates to:
  /// **'Composing music'**
  String get productionMusic;

  /// No description provided for @productionChecking.
  ///
  /// In en, this message translates to:
  /// **'Watching and checking the video'**
  String get productionChecking;

  /// No description provided for @productionShot.
  ///
  /// In en, this message translates to:
  /// **'Store screenshot: {name}'**
  String productionShot(String name);

  /// No description provided for @productionBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building the app'**
  String get productionBuilding;

  /// No description provided for @productionBuilt.
  ///
  /// In en, this message translates to:
  /// **'Built the app'**
  String get productionBuilt;

  /// No description provided for @productionReading.
  ///
  /// In en, this message translates to:
  /// **'Reading {file}'**
  String productionReading(String file);

  /// No description provided for @productionHasRead.
  ///
  /// In en, this message translates to:
  /// **'Read {file}'**
  String productionHasRead(String file);

  /// No description provided for @productionSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching the code: {text}'**
  String productionSearching(String text);

  /// No description provided for @productionSearched.
  ///
  /// In en, this message translates to:
  /// **'Searched the code: {text}'**
  String productionSearched(String text);

  /// No description provided for @productionWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing {file}'**
  String productionWriting(String file);

  /// No description provided for @productionWrote.
  ///
  /// In en, this message translates to:
  /// **'Wrote {file}'**
  String productionWrote(String file);

  /// No description provided for @productionRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording {scene}'**
  String productionRecording(String scene);

  /// No description provided for @productionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded {scene}'**
  String productionRecorded(String scene);

  /// Sent to Claude.
  ///
  /// In en, this message translates to:
  /// **'Make the video \"{title}\" in Reji (project_id: {id}). If it was started before, continue where it stopped.'**
  String productionStartPrompt(String title, int id);

  /// No description provided for @productionClaudeStopped.
  ///
  /// In en, this message translates to:
  /// **'Claude stopped unexpectedly.'**
  String get productionClaudeStopped;

  /// No description provided for @productionClaudeStoppedWith.
  ///
  /// In en, this message translates to:
  /// **'Claude stopped: {details}'**
  String productionClaudeStoppedWith(String details);

  /// No description provided for @settingsConnection.
  ///
  /// In en, this message translates to:
  /// **'Claude connection'**
  String get settingsConnection;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The code and frames it reads go to Claude. Videos stay on your Mac.'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerminalNote.
  ///
  /// In en, this message translates to:
  /// **'To use it from a terminal too'**
  String get settingsTerminalNote;

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Claude\'s permissions'**
  String get settingsPermissions;

  /// No description provided for @settingsReadCode.
  ///
  /// In en, this message translates to:
  /// **'Read the project code'**
  String get settingsReadCode;

  /// No description provided for @settingsReadCodeNote.
  ///
  /// In en, this message translates to:
  /// **'Reads a copy and never touches your own code'**
  String get settingsReadCodeNote;

  /// No description provided for @settingsUseSimulator.
  ///
  /// In en, this message translates to:
  /// **'Open and use the app in the simulator'**
  String get settingsUseSimulator;

  /// No description provided for @settingsUseSimulatorNote.
  ///
  /// In en, this message translates to:
  /// **'When off, you add the recordings'**
  String get settingsUseSimulatorNote;

  /// No description provided for @settingsSkipScriptReview.
  ///
  /// In en, this message translates to:
  /// **'Record without showing me the script'**
  String get settingsSkipScriptReview;

  /// No description provided for @settingsSkipScriptReviewNote.
  ///
  /// In en, this message translates to:
  /// **'When off, you approve the script first'**
  String get settingsSkipScriptReviewNote;

  /// No description provided for @settingsTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get settingsTools;

  /// No description provided for @settingsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get settingsChecking;

  /// No description provided for @settingsNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get settingsNotInstalled;

  /// No description provided for @settingsSimulator.
  ///
  /// In en, this message translates to:
  /// **'iOS simulator'**
  String get settingsSimulator;

  /// No description provided for @settingsSimulatorPurpose.
  ///
  /// In en, this message translates to:
  /// **'Recordings and screenshots'**
  String get settingsSimulatorPurpose;

  /// No description provided for @settingsFlutterPurpose.
  ///
  /// In en, this message translates to:
  /// **'Building and using the copy of the app'**
  String get settingsFlutterPurpose;

  /// No description provided for @settingsFfmpegPurpose.
  ///
  /// In en, this message translates to:
  /// **'Joining and rendering'**
  String get settingsFfmpegPurpose;

  /// No description provided for @settingsVoiceover.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get settingsVoiceover;

  /// No description provided for @settingsNaturalVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Close to a human voice. Runs on your Mac and may be published'**
  String get settingsNaturalVoiceNote;

  /// No description provided for @settingsMacVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'For drafts only. Apple does not allow these voices in shared videos'**
  String get settingsMacVoiceNote;

  /// No description provided for @settingsVoiceOffNote.
  ///
  /// In en, this message translates to:
  /// **'Videos have only text and music'**
  String get settingsVoiceOffNote;

  /// No description provided for @settingsNaturalVoice.
  ///
  /// In en, this message translates to:
  /// **'Natural voice'**
  String get settingsNaturalVoice;

  /// No description provided for @settingsMacVoice.
  ///
  /// In en, this message translates to:
  /// **'Mac voice (draft)'**
  String get settingsMacVoice;

  /// No description provided for @settingsCharacter.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get settingsCharacter;

  /// No description provided for @settingsCharacterNote.
  ///
  /// In en, this message translates to:
  /// **'The same person speaks in every video'**
  String get settingsCharacterNote;

  /// No description provided for @settingsDefne.
  ///
  /// In en, this message translates to:
  /// **'Defne, warm'**
  String get settingsDefne;

  /// No description provided for @settingsMert.
  ///
  /// In en, this message translates to:
  /// **'Mert, confident'**
  String get settingsMert;

  /// No description provided for @settingsDerya.
  ///
  /// In en, this message translates to:
  /// **'Derya, energetic'**
  String get settingsDerya;

  /// No description provided for @settingsKaan.
  ///
  /// In en, this message translates to:
  /// **'Kaan, calm'**
  String get settingsKaan;

  /// No description provided for @settingsListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get settingsListen;

  /// No description provided for @settingsPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get settingsPreparing;

  /// No description provided for @settingsVoiceModel.
  ///
  /// In en, this message translates to:
  /// **'Voice model'**
  String get settingsVoiceModel;

  /// No description provided for @settingsVoiceModelNote.
  ///
  /// In en, this message translates to:
  /// **'VoxCPM2, Apache 2.0. Downloaded once, then works offline'**
  String get settingsVoiceModelNote;

  /// No description provided for @settingsNeedsUv.
  ///
  /// In en, this message translates to:
  /// **'First run \"brew install uv\" in a terminal'**
  String get settingsNeedsUv;

  /// No description provided for @settingsNeedsAppleSilicon.
  ///
  /// In en, this message translates to:
  /// **'Needs a Mac with Apple silicon'**
  String get settingsNeedsAppleSilicon;

  /// No description provided for @settingsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download (3.2 GB)'**
  String get settingsDownload;

  /// No description provided for @settingsVoiceOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsVoiceOff;

  /// No description provided for @settingsOutputFolder.
  ///
  /// In en, this message translates to:
  /// **'Output folder'**
  String get settingsOutputFolder;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get settingsInterfaceLanguage;

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'Source available, MIT + Commons Clause'**
  String get settingsLicense;

  /// No description provided for @settingsOpenGithub.
  ///
  /// In en, this message translates to:
  /// **'Open on GitHub'**
  String get settingsOpenGithub;

  /// No description provided for @settingsVoiceIsOff.
  ///
  /// In en, this message translates to:
  /// **'The voiceover is off. You can turn it on in Settings.'**
  String get settingsVoiceIsOff;

  /// No description provided for @settingsVoiceUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The sound file could not be read.'**
  String get settingsVoiceUnreadable;

  /// No description provided for @settingsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading, {percent}%'**
  String settingsDownloading(int percent);

  /// No description provided for @settingsVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice could not be made: {details}'**
  String settingsVoiceFailed(String details);

  /// No description provided for @settingsSystemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get settingsSystemLanguage;

  /// No description provided for @shotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Store screenshots'**
  String get shotsTitle;

  /// No description provided for @shotsNew.
  ///
  /// In en, this message translates to:
  /// **'New screenshots'**
  String get shotsNew;

  /// No description provided for @shotsNewNote.
  ///
  /// In en, this message translates to:
  /// **'Claude takes the pictures and designs the screenshots.'**
  String get shotsNewNote;

  /// No description provided for @shotsNewHint.
  ///
  /// In en, this message translates to:
  /// **'For example: highlight group chat, use dark colors'**
  String get shotsNewHint;

  /// No description provided for @shotsNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No screenshots yet. Start with New screenshots.'**
  String get shotsNoProjects;

  /// No description provided for @shotsProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} screenshots'**
  String shotsProjectTitle(String app);

  /// No description provided for @shotsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no screenshots yet} =1{1 screenshot} other{{count} screenshots}}'**
  String shotsCount(int count);

  /// No description provided for @shotsText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get shotsText;

  /// No description provided for @shotsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get shotsPhone;

  /// No description provided for @shotsImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get shotsImage;

  /// No description provided for @shotsLayoutTop.
  ///
  /// In en, this message translates to:
  /// **'Text above'**
  String get shotsLayoutTop;

  /// No description provided for @shotsLayoutBottom.
  ///
  /// In en, this message translates to:
  /// **'Text below'**
  String get shotsLayoutBottom;

  /// No description provided for @shotsLayoutTilted.
  ///
  /// In en, this message translates to:
  /// **'3D phone'**
  String get shotsLayoutTilted;

  /// No description provided for @shotsLayoutClose.
  ///
  /// In en, this message translates to:
  /// **'Close-up'**
  String get shotsLayoutClose;

  /// No description provided for @shotsLayoutDuo.
  ///
  /// In en, this message translates to:
  /// **'Two phones'**
  String get shotsLayoutDuo;

  /// No description provided for @shotsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Write your headline'**
  String get shotsNewTitle;

  /// No description provided for @shotsNewText.
  ///
  /// In en, this message translates to:
  /// **'Write your text here'**
  String get shotsNewText;

  /// No description provided for @shotsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add screenshot'**
  String get shotsAdd;

  /// No description provided for @shotsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get shotsDuplicate;

  /// No description provided for @shotsMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Bring forward'**
  String get shotsMoveUp;

  /// No description provided for @shotsMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Send backward'**
  String get shotsMoveDown;

  /// No description provided for @shotsMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get shotsMoveLeft;

  /// No description provided for @shotsMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get shotsMoveRight;

  /// No description provided for @shotsCopyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Copy to the other language'**
  String get shotsCopyLanguage;

  /// No description provided for @shotsExportOne.
  ///
  /// In en, this message translates to:
  /// **'Export this'**
  String get shotsExportOne;

  /// No description provided for @shotsExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all'**
  String get shotsExportAll;

  /// No description provided for @shotsExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting'**
  String get shotsExporting;

  /// No description provided for @shotsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No screenshots yet. Add one yourself or write \"prepare the store screenshots\" to Claude.'**
  String get shotsEmpty;

  /// No description provided for @shotsLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get shotsLayers;

  /// No description provided for @shotsBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get shotsBackground;

  /// No description provided for @shotsPalettes.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get shotsPalettes;

  /// No description provided for @shotsLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get shotsLayout;

  /// No description provided for @shotsApplyLayout.
  ///
  /// In en, this message translates to:
  /// **'Your texts stay, the arrangement changes'**
  String get shotsApplyLayout;

  /// No description provided for @shotsColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get shotsColor;

  /// No description provided for @shotsColor2.
  ///
  /// In en, this message translates to:
  /// **'Second color'**
  String get shotsColor2;

  /// No description provided for @shotsAngle.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get shotsAngle;

  /// No description provided for @shotsGlow.
  ///
  /// In en, this message translates to:
  /// **'Soft glow'**
  String get shotsGlow;

  /// No description provided for @shotsApplyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to all screenshots'**
  String get shotsApplyToAll;

  /// No description provided for @shotsFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get shotsFont;

  /// No description provided for @shotsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get shotsFontSize;

  /// No description provided for @shotsWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get shotsWeight;

  /// No description provided for @shotsAlign.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get shotsAlign;

  /// No description provided for @shotsLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get shotsLeft;

  /// No description provided for @shotsCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get shotsCenter;

  /// No description provided for @shotsRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get shotsRight;

  /// No description provided for @shotsOwnImage.
  ///
  /// In en, this message translates to:
  /// **'Your own image'**
  String get shotsOwnImage;

  /// No description provided for @shotsBoxWidth.
  ///
  /// In en, this message translates to:
  /// **'Box width'**
  String get shotsBoxWidth;

  /// No description provided for @shotsLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Line height'**
  String get shotsLineHeight;

  /// No description provided for @shotsOpacity.
  ///
  /// In en, this message translates to:
  /// **'Opacity'**
  String get shotsOpacity;

  /// No description provided for @shotsTurn.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get shotsTurn;

  /// No description provided for @shotsTilt.
  ///
  /// In en, this message translates to:
  /// **'3D tilt'**
  String get shotsTilt;

  /// No description provided for @shotsFrame.
  ///
  /// In en, this message translates to:
  /// **'Phone frame'**
  String get shotsFrame;

  /// No description provided for @shotsFrameColor.
  ///
  /// In en, this message translates to:
  /// **'Frame color'**
  String get shotsFrameColor;

  /// No description provided for @shotsSource.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get shotsSource;

  /// No description provided for @shotsMoment.
  ///
  /// In en, this message translates to:
  /// **'Video moment'**
  String get shotsMoment;

  /// No description provided for @shotsPickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose from computer'**
  String get shotsPickImage;

  /// No description provided for @shotsCorners.
  ///
  /// In en, this message translates to:
  /// **'Corner radius'**
  String get shotsCorners;

  /// No description provided for @shotsAddFont.
  ///
  /// In en, this message translates to:
  /// **'Add font'**
  String get shotsAddFont;

  /// No description provided for @shotsBadFont.
  ///
  /// In en, this message translates to:
  /// **'This font could not be opened.'**
  String get shotsBadFont;

  /// No description provided for @shotsBadImage.
  ///
  /// In en, this message translates to:
  /// **'This image could not be opened.'**
  String get shotsBadImage;

  /// No description provided for @shotsNone.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get shotsNone;

  /// No description provided for @shotsRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get shotsRegular;

  /// No description provided for @shotsMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get shotsMedium;

  /// No description provided for @shotsSemiBold.
  ///
  /// In en, this message translates to:
  /// **'Semibold'**
  String get shotsSemiBold;

  /// No description provided for @shotsBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get shotsBold;

  /// No description provided for @shotsExtraBold.
  ///
  /// In en, this message translates to:
  /// **'Extra bold'**
  String get shotsExtraBold;

  /// No description provided for @shotsNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Click a text, phone or image to edit it.'**
  String get shotsNothingSelected;

  /// No description provided for @shotsClaudeHint.
  ///
  /// In en, this message translates to:
  /// **'Write to Claude: shorten the headline, change the colors…'**
  String get shotsClaudeHint;

  /// Sent to Claude. Tells it which image is open.
  ///
  /// In en, this message translates to:
  /// **'{message}\n(Open store screenshot: {id})'**
  String shotsAbout(String message, String id);

  /// No description provided for @shotsExported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 screenshot exported} other{{count} screenshots exported}}'**
  String shotsExported(int count);

  /// No description provided for @shotsFailed.
  ///
  /// In en, this message translates to:
  /// **'The screenshot could not be exported: {details}'**
  String shotsFailed(String details);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
