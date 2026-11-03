// Prints a digest of Claude Code sessions, the evidence for AI_USAGE.md
// (assignment §7.2): the user's prompts, the models that replied, the answers
// given to Claude's questions and the files Claude wrote, for one local date.
//
// Claude Code keeps one JSONL transcript per session in
// ~/.claude/projects/<workspace path, every non-alphanumeric character
// replaced by '-'>/<session id>.jsonl. A folder argument reads every .jsonl
// file in it. Only the Dart SDK is used, so it runs without a pubspec.
import 'dart:convert';
import 'dart:io';

const _usage = '''
Usage: dart session_digest.dart [--date YYYY-MM-DD] [--max-chars N] <transcript.jsonl | folder>...

  --date       Keep only records from this local date (default: every date).
  --max-chars  Cut each prompt and answer after N characters (default 800).
''';

// Tools whose input names the file they change.
const _writeTools = {'Write', 'Edit', 'MultiEdit', 'NotebookEdit'};

Future<void> main(List<String> args) async {
  stdout.encoding = utf8;
  String? date;
  var maxChars = 800;
  final paths = <String>[];
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--date' when i + 1 < args.length:
        date = args[++i];
      case '--max-chars' when i + 1 < args.length:
        maxChars = int.tryParse(args[++i]) ?? maxChars;
      case '-h' || '--help':
        stdout.write(_usage);
        return;
      default:
        paths.add(args[i]);
    }
  }
  if (paths.isEmpty) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }

  final sessions = <_Session>[];
  for (final file in _transcripts(paths)) {
    final session = await _Session.read(file, date);
    if (session.first != null) sessions.add(session);
  }
  if (sessions.isEmpty) {
    stderr.writeln('No session has records${date == null ? '' : ' on $date'}.');
    exitCode = 1;
    return;
  }
  sessions.sort((a, b) => a.first!.compareTo(b.first!));

  final offset = DateTime.now().timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = offset.inHours.abs().toString().padLeft(2, '0');
  final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
  stdout.writeln(
    '# Session digest${date == null ? '' : ' for $date'} '
    '(local time, UTC$sign$hours:$minutes)',
  );
  for (final session in sessions) {
    stdout.write(session.render(maxChars));
  }
  stdout.writeln(
    '\nNot shown: Claude\'s replies, and files changed through shell commands. '
    'Read the transcript for those.',
  );
}

Iterable<File> _transcripts(List<String> paths) sync* {
  for (final path in paths) {
    if (FileSystemEntity.isDirectorySync(path)) {
      final files = Directory(path)
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.jsonl'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      yield* files;
    } else {
      yield File(path);
    }
  }
}

/// What one transcript holds for the chosen date.
final class _Session {
  _Session(this.id);

  final String id;
  final cwds = <String>{};
  final models = <String, int>{};

  /// Tool name → calls, so the log can name the MCP servers and subagents
  /// a session really used.
  final tools = <String, int>{};
  final prompts = <(DateTime, String)>[];
  final answers = <(DateTime, String)>[];

  /// File path → tool name → times used, in the order of the first write.
  final writes = <String, Map<String, int>>{};
  DateTime? first;
  DateTime? last;
  var compactions = 0;
  var subagentRecords = 0;

  static Future<_Session> read(File file, String? date) async {
    final name = file.uri.pathSegments.last;
    final session = _Session(name.substring(0, name.length.clamp(0, 8)));
    final lines = file
        .openRead()
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter());
    await for (final line in lines) {
      final Object? decoded;
      try {
        decoded = jsonDecode(line);
      } on FormatException {
        continue;
      }
      if (decoded is! Map<String, dynamic>) continue;
      final time = DateTime.tryParse('${decoded['timestamp']}')?.toLocal();
      if (time == null) continue;
      if (date != null && _day(time) != date) continue;
      session._add(decoded, time);
    }
    return session;
  }

  void _add(Map<String, dynamic> record, DateTime time) {
    final type = record['type'];
    if (type == 'attachment') {
      _addQueuedPrompt(record, time);
      return;
    }
    if (type != 'user' && type != 'assistant') return;
    // Subagent turns repeat work the main thread already reports.
    if (record['isSidechain'] == true) {
      subagentRecords++;
      return;
    }
    first ??= time;
    last = time;
    if (record['cwd'] case final String cwd) cwds.add(cwd);
    final message = record['message'];
    if (message is! Map<String, dynamic>) return;
    if (type == 'assistant') {
      _addReply(message);
    } else if (record['isCompactSummary'] == true) {
      compactions++;
    } else if (record['isMeta'] != true) {
      _addUserTurn(message['content'], record['toolUseResult'], time);
    }
  }

  /// A prompt typed while Claude is still working waits in a queue and is
  /// stored as an attachment, not as a user record.
  void _addQueuedPrompt(Map<String, dynamic> record, DateTime time) {
    if (record['isSidechain'] == true) return;
    if (record['attachment'] case {
      'type': 'queued_command',
      'commandMode': 'prompt',
      'prompt': final Object? prompt,
    }) {
      final typed = _typedText(prompt);
      if (typed.isEmpty) return;
      first ??= time;
      last = time;
      // The marker goes first, so cutting a long prompt doesn't drop it.
      prompts.add((time, '(queued) $typed'));
    }
  }

  void _addReply(Map<String, dynamic> message) {
    if (message['model'] case final String model when model != '<synthetic>') {
      models[model] = (models[model] ?? 0) + 1;
    }
    final content = message['content'];
    if (content is! List<dynamic>) return;
    for (final block in content.whereType<Map<String, dynamic>>()) {
      if (block['type'] != 'tool_use') continue;
      final tool = '${block['name']}';
      tools[tool] = (tools[tool] ?? 0) + 1;
      final input = block['input'];
      if (!_writeTools.contains(tool)) continue;
      if (input is! Map<String, dynamic>) continue;
      final path = input['file_path'] ?? input['notebook_path'];
      if (path is! String) continue;
      final counts = writes.putIfAbsent(path, () => {});
      counts[tool] = (counts[tool] ?? 0) + 1;
    }
  }

  void _addUserTurn(Object? content, Object? toolResult, DateTime time) {
    // Answers to AskUserQuestion: the structured result keeps each question
    // with its header, so the digest can show which decision was made.
    if (toolResult case {
      'questions': final List<dynamic> questions,
      'answers': final Map<String, dynamic> given,
    }) {
      for (final MapEntry(key: question, value: answer) in given.entries) {
        final header = questions
            .whereType<Map<String, dynamic>>()
            .where((q) => q['question'] == question)
            .map((q) => q['header'])
            .firstOrNull;
        answers.add((time, '[${header ?? question}] $answer'));
      }
      return;
    }
    final typed = _typedText(content);
    if (typed.isNotEmpty) prompts.add((time, typed));
  }

  String render(int maxChars) {
    final out = StringBuffer();
    // The shortest working directory is the workspace root; subfolders
    // (for example packages/domain) show up when a command ran inside them.
    final root = cwds.isEmpty
        ? null
        : cwds.reduce((a, b) => a.length <= b.length ? a : b);
    final workspace = root == null ? 'unknown workspace' : _lastSegment(root);
    out.writeln(
      '\n## Session $id — $workspace, '
      '${_clock(first!)}–${_clock(last!)}',
    );
    final replies = models.entries.map((e) => '${e.key} (${e.value} replies)');
    out.writeln('Models: ${replies.isEmpty ? 'none' : replies.join(', ')}');
    final calls = tools.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (calls.isNotEmpty) {
      out.writeln(
        'Tools called: ${calls.map((e) => '${e.key} ${e.value}').join(', ')}',
      );
    }
    if (compactions > 0) {
      out.writeln(
        'Compacted $compactions time(s); the summary prompts are left out.',
      );
    }
    if (subagentRecords > 0) {
      out.writeln('Subagent records left out: $subagentRecords');
    }
    _section(out, 'Prompts', prompts, maxChars);
    _section(out, "Answers to Claude's questions", answers, maxChars);
    if (writes.isNotEmpty) {
      out.writeln('\n### Files written (${writes.length})');
      for (final MapEntry(key: path, value: counts) in writes.entries) {
        final tools = counts.entries.map((e) => '${e.key} ${e.value}');
        out.writeln('- ${_relative(path, root)} (${tools.join(', ')})');
      }
    }
    return out.toString();
  }
}

/// What the user typed in a message. Tags (<system-reminder>, <command-name>,
/// IDE context) and interruption notices are added by the client, so they
/// are left out.
String _typedText(Object? content) {
  final texts = switch (content) {
    final String text => [text],
    final List<dynamic> blocks => [
      for (final block in blocks.whereType<Map<String, dynamic>>())
        if (block['type'] == 'text') '${block['text']}',
    ],
    _ => const <String>[],
  };
  return texts
      .map((text) => text.trim())
      .where((text) => text.isNotEmpty)
      .where((text) => !text.startsWith('<') && !text.startsWith('[Request'))
      .join('\n');
}

void _section(
  StringBuffer out,
  String title,
  List<(DateTime, String)> items,
  int maxChars,
) {
  if (items.isEmpty) return;
  out.writeln('\n### $title (${items.length})');
  for (final (time, text) in items) {
    out.writeln('- ${_clock(time)} ${_cut(text, maxChars)}');
  }
}

String _cut(String text, int maxChars) {
  final flat = text.replaceAll(RegExp(r'\s*\n\s*'), ' | ');
  if (flat.length <= maxChars) return flat;
  final rest = flat.length - maxChars;
  return '${flat.substring(0, maxChars)} […$rest more characters]';
}

/// A path inside the workspace, relative to it. Paths outside keep only
/// their last two segments, so the digest doesn't spread personal folders.
String _relative(String path, String? root) {
  final normalized = path.replaceAll('\\', '/');
  if (root != null) {
    final base = '${root.replaceAll('\\', '/')}/';
    if (normalized.toLowerCase().startsWith(base.toLowerCase())) {
      return normalized.substring(base.length);
    }
  }
  final segments = normalized.split('/').where((s) => s.isNotEmpty).toList();
  final tail = segments.skip(segments.length < 2 ? 0 : segments.length - 2);
  return '(outside the workspace) .../${tail.join('/')}';
}

String _lastSegment(String path) =>
    path.replaceAll('\\', '/').split('/').lastWhere((s) => s.isNotEmpty);

String _day(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

String _clock(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';
