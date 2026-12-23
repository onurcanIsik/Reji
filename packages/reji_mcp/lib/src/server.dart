import 'dart:convert';

import 'package:mcp_dart/mcp_dart.dart';
import 'package:reji_core/reji_core.dart';

import 'app_client.dart';

const _instructions = '''
Reji makes promo videos for the user's own app. The user creates a project in
Reji and you produce it. Speak and write in the user's language.

Mark each step active with set_step when you start it and done when it is
finished, with a short detail. Use log_activity for the moments the user would
care about, not for every command. Answers about a project can carry new
messages from the user: follow them. When paused is true, stop working and tell
the user you are waiting. Respect the permissions in get_project.

inspect: call get_project. app.path is a private copy of the app that you may
change freely; the user's own project is never touched. Find what makes the app
worth showing.

script: write a short hook, scenes and closing line in every requested language
and save the script with log_activity. Unless permissions.skip_script_review is
true, ask the user to approve it and end your turn.

record: needs permissions.use_simulator. Record one clip per scene of the
script, 3 to 12 seconds each.
1. Write lib/reji_demo.dart in the copy. It imports reji_scene.dart, which Reji
   puts there; read that file for the full list of actions:

     Future<void> main() => playScenes(startDemo, {
       'chat': (s) async {
         await s.tap(find.text('Elif'));
         await s.type(find.byType(TextField), 'Yoldayim');
         await s.scroll(find.byType(ListView), 300);
         await s.wait(0.5);
       },
     });

   startDemo starts the app as main() would, but filled with believable made-up
   data and already past onboarding, login and permission questions. Change the
   copy so that it needs no server, account, camera or Bluetooth. Never use real
   people or real keys. When a pubspec path dependency is relative, make it
   absolute from app.original_path.
2. Call build_demo and fix what it reports.
3. Call record_scene for each scene and look at the returned sheet, one picture
   per second. Record again when it shows an error, an empty screen, a loading
   spinner or the wrong language. The same scene name replaces the clip.
After changing Dart code, build again before recording.

edit: build the video from the clips with the timeline tools, usually 12 to 30
seconds. The user watches every change live in the editor, so work from the
start of the video to the end, one change at a time.
- The frame is 1080 x 1920. With a background colour a clip sits in a phone and
  text goes above it; Reji keeps the whole phone visible and makes it larger
  while there is no text. Without a background the clip fills the screen and
  text covers the top of the app. Give nearly every clip a background, in deep
  colours that suit the app and contrast with its screens. Change the colour
  between chapters, not on every cut.
- Open with the hook in the first second. Keep each text under 8 words and on
  screen for at least 1.5 seconds. Put the one or two words that matter between
  asterisks, as in "Ask it *anything*", to colour them. Leave no gaps between
  video clips.
- Without an effect Reji picks one that fits. Set effect only for a reason:
  tilt or rise for the opening, zoom for a detail, float for a calm screen,
  still when the recording itself moves a lot. For texts: rise word by word,
  pop for a short punch line, type for something typed, still for small print.
- Use media_start to skip slow openings; the sheets in .reji show what happens
  when.
- For two languages add each text once per language. Clips without a language
  appear in both.
- The user can edit too. Call get_timeline before you change an existing edit.
  A message may end with the clip that was selected; it is about that clip.
- Transitions sit on a cut between two video clips and make a soft sound. Give
  most cuts one of 0.5 to 0.8 seconds. Choose one kind as the usual one, such as
  slide or push, and one special kind, such as zoom, flip or circle, for the
  biggest moment. Add them after the cuts are final; move them again when a cut
  moves.

voice: skip it when brief.narration is textOnly. It comes after edit. Write what
is said for the ear, not a copy of the text on the screen: short, natural
sentences as in a good commercial, with an exclamation or a question where a
person would use one. Spell numbers, abbreviations and foreign or made-up names
as they are spoken in that language; for Turkish write "Notely" as "Notli". Do
not send single words, they are often misheard. Add one narration per scene with
add_narration, 0.2 seconds after the scene starts. The answer tells how long it
is; when it does not fit, say less or make the scene longer, and keep the clips,
texts and transitions together. When voice in get_project is natural, the voice
may be published. When it is draft, tell the user once that Apple does not
allow publishing it, and that they can install the natural voice in Reji's
settings or use their own recording.

Then add music that fits the app with add_music, once, after the length is
final. Keep it at 0.2 to 0.3 under a voice, and up to 0.6 without one.

store images: only when brief.output is storeShots or both, or when the user
asks. Make 4 to 6 with add_shot, one benefit each, the strongest first. The
headline says what the user gets, not what the screen is called. Pick a second
where the screen is full and still. Keep one font and one family of colours;
textTop is the usual layout, with tilted or duo for one or two of them. Look at
every returned picture and fix headlines that break badly. The user can change
everything about them by hand, so pass shot_id to replace an image only when it
is wrong or the user asks. A message may end with the id of the open image. With
storeShots there is no video: skip edit, voice and music.

review: call check_video for each language and look at the sheet, one picture
per second. Check that texts are readable and complete, that nothing is black or
empty, and that the order tells the story. Fix what you find, check again, then
mark review done. The user exports the files with the button in the editor.
''';

McpServer createServer(AppClient app) {
  final server = McpServer(
    const Implementation(name: 'reji', version: '0.1.0'),
    options: const McpServerOptions(
      capabilities: ServerCapabilities(tools: ServerCapabilitiesTools()),
      instructions: _instructions,
    ),
  );

  void add(
    String name,
    String description, {
    Map<String, JsonSchema> properties = const {},
    Map<String, JsonSchema> optional = const {},
    bool readOnly = false,
  }) => server.registerTool(
    name,
    description: description,
    inputSchema: JsonSchema.object(
      properties: {...properties, ...optional},
      required: properties.keys.toList(),
    ),
    annotations: ToolAnnotations(
      readOnlyHint: readOnly,
      destructiveHint: false,
      openWorldHint: false,
    ),
    callback: (arguments, _) async {
      try {
        return _text(jsonEncode(await app.call(name, arguments)));
      } on AppException catch (error) {
        return _text(error.message, isError: true);
      }
    },
  );

  final projectId = JsonSchema.integer(description: 'Id from list_projects.');

  add(
    BridgeTool.listProjects,
    'Lists the video projects in Reji, newest first.',
    readOnly: true,
  );
  add(
    BridgeTool.getProject,
    'Returns the brief, the copy of the app, the permissions, the steps, the '
    'clips, the store images and all messages from the user.',
    properties: {'project_id': projectId},
    readOnly: true,
  );
  add(
    BridgeTool.setStep,
    'Shows the progress of a production step in Reji.',
    properties: {
      'project_id': projectId,
      'step': JsonSchema.string(
        enumValues: [for (final stage in ProductionStage.values) stage.name],
      ),
      'status': JsonSchema.string(
        enumValues: [for (final status in StepStatus.values) status.name],
      ),
      'detail': JsonSchema.string(
        description: 'A few words, such as "3 features found".',
      ),
    },
  );
  add(
    BridgeTool.logActivity,
    'Adds a line to the activity list that the user watches.',
    properties: {'project_id': projectId, 'message': JsonSchema.string()},
  );
  add(
    BridgeTool.readMessages,
    'Returns messages that the user wrote since the last answer.',
    properties: {'project_id': projectId},
  );
  add(
    BridgeTool.buildDemo,
    'Builds lib/reji_demo.dart from the copy and installs it in the simulator. '
    'Takes a few minutes the first time.',
    properties: {'project_id': projectId},
  );
  add(
    BridgeTool.recordScene,
    'Plays one scene of lib/reji_demo.dart in the simulator and saves the clip '
    'in Reji. Returns its length and a sheet with one picture per second.',
    properties: {
      'project_id': projectId,
      'scene': JsonSchema.string(
        description: 'A key of the scenes map, using a-z, 0-9, - and _.',
      ),
      'language': JsonSchema.string(enumValues: ['tr', 'en']),
    },
  );

  final start = JsonSchema.number(description: 'Seconds in the video.');
  final end = JsonSchema.number(description: 'Seconds in the video.');
  final clipId = JsonSchema.string(description: 'Id from get_timeline.');
  final volume = JsonSchema.number(
    description: 'From 0 to 1. For narration, music and transitions.',
  );
  final content = {
    'media': JsonSchema.string(
      description: 'For video: name of a recorded clip, such as chat.mp4.',
    ),
    'media_start': JsonSchema.number(
      description: 'For video: seconds to skip at the start of the media.',
    ),
    'background': JsonSchema.string(
      description: 'For video: #RRGGBB, or none to fill the screen.',
    ),
    'text': JsonSchema.string(
      description: 'For text: what to show. *Words* get the accent colour.',
    ),
    'effect': JsonSchema.string(
      description:
          'For video: zoom, tilt, float, rise or still. For text: rise, pop, '
          'type or still.',
    ),
    'language': JsonSchema.string(enumValues: ['tr', 'en', 'both']),
  };

  add(
    BridgeTool.getTimeline,
    'Returns the clips on the timeline, including changes by the user.',
    properties: {'project_id': projectId},
    readOnly: true,
  );
  add(
    BridgeTool.addClip,
    'Adds a clip to the video or text track. Clips on the same track cannot '
    'overlap. Returns its id and the timeline.',
    properties: {
      'project_id': projectId,
      'track': JsonSchema.string(enumValues: ['video', 'text']),
      'start': start,
      'end': end,
    },
    optional: content,
  );
  add(
    BridgeTool.updateClip,
    'Moves, trims or changes a clip. Leave out what stays the same.',
    properties: {'project_id': projectId, 'clip_id': clipId},
    optional: {'start': start, 'end': end, 'volume': volume, ...content},
  );
  add(
    BridgeTool.removeClip,
    'Removes a clip of any track from the timeline.',
    properties: {'project_id': projectId, 'clip_id': clipId},
  );
  final oneLanguage = JsonSchema.string(enumValues: ['tr', 'en']);
  add(
    BridgeTool.addTransition,
    'Adds a transition on the cut between two video clips.',
    properties: {
      'project_id': projectId,
      'at': JsonSchema.number(description: 'Second of the cut.'),
      'kind': JsonSchema.string(
        enumValues: ['fade', 'slide', 'push', 'zoom', 'flip', 'circle'],
      ),
    },
    optional: {
      'seconds': JsonSchema.number(description: '0.3 to 1.5, usually 0.6.'),
      'volume': JsonSchema.number(description: 'Of its sound, from 0 to 1.'),
    },
  );
  add(
    BridgeTool.addNarration,
    'Reads a text aloud and puts it on the narration track. Returns how long '
    'it is.',
    properties: {
      'project_id': projectId,
      'text': JsonSchema.string(),
      'start': start,
      'language': oneLanguage,
    },
  );
  add(
    BridgeTool.addMusic,
    'Composes music for the whole video and puts it on the music track.',
    properties: {
      'project_id': projectId,
      'mood': JsonSchema.string(enumValues: ['calm', 'warm', 'upbeat']),
    },
    optional: {'volume': volume},
  );
  add(
    BridgeTool.checkVideo,
    'Renders the video and returns a sheet with one picture per second.',
    properties: {'project_id': projectId, 'language': oneLanguage},
  );
  add(
    BridgeTool.addShot,
    'Makes a store image that the user can edit in Reji. Returns its id and a '
    'picture of it.',
    properties: {
      'project_id': projectId,
      'text': JsonSchema.string(description: 'Headline under 7 words.'),
      'media': JsonSchema.string(description: 'Name of a recorded clip.'),
      'second': JsonSchema.number(description: 'Second in the recording.'),
      'background': JsonSchema.string(description: '#RRGGBB'),
      'language': oneLanguage,
    },
    optional: {
      'shot_id': JsonSchema.string(description: 'Replaces this image.'),
      'subtitle': JsonSchema.string(description: 'A short line below.'),
      'background2': JsonSchema.string(
        description: '#RRGGBB at the bottom, for a gradient.',
      ),
      'text_color': JsonSchema.string(description: '#RRGGBB, usually white.'),
      'layout': JsonSchema.string(
        enumValues: ['textTop', 'textBottom', 'tilted', 'close', 'duo'],
        description:
            'tilted turns the phone in 3D, close shows its upper part large, '
            'duo shows two phones.',
      ),
      'font': JsonSchema.string(
        description: "Leave out for the user's choice.",
        enumValues: [
          'Inter',
          'Montserrat',
          'Space Grotesk',
          'Bricolage Grotesque',
          'Nunito',
          'Playfair Display',
          'Caveat',
        ],
      ),
      'media2': JsonSchema.string(description: 'For duo: the phone behind.'),
      'second2': JsonSchema.number(),
    },
  );
  add(
    BridgeTool.removeShot,
    'Removes a store image.',
    properties: {
      'project_id': projectId,
      'shot_id': JsonSchema.string(description: 'Id from get_project.'),
    },
  );
  return server;
}

CallToolResult _text(String text, {bool isError = false}) => CallToolResult(
  content: [TextContent(text: text)],
  isError: isError,
);
