// Checks HexaBlock's layer boundaries by reading pubspec dependencies and
// import/export directives:
// - ARC-01: dependencies between packages point inward only;
// - ARC-02: the domain depends on no package and imports no I/O, JSON or UI,
//   and no package imports a file outside its own lib/ (such as tools/);
// - ARC-03: use cases depend only on the domain and their own ports;
// - ARC-05: the application layer imports no Flutter or I/O, and in the app
//   (app/lib) only main, the composition root, imports the domain or the
//   application layer: screens and widgets reach them through the adapters;
// - FOLDERS: the domain's folders import each other in their layer order.
//
// Usage: dart check_imports.dart [repository root]
// Exits with 0 when every rule holds, 1 when one is broken, 64 on bad
// arguments. Only the Dart SDK is used, so it runs without a pubspec.
import 'dart:io';

// Baseline section 5, innermost first. A package may depend only on the
// packages before it. The app in app/ is the outermost layer (frameworks and
// main), so its pubspec may depend on all of them.
const _layers = ['domain', 'application', 'adapters'];

// FOLDERS: which domain folders each folder may
// import. The core folders import in their layer order, and every folder may
// import `shared`: it holds what the engine and the variants share (the
// scoring policy, the piece source, the factory interface), which is its
// point. Any `variants/<name>` folder may import the core folders and itself,
// never another variant, so a new variant needs no entry here. A file placed
// directly under `variants/` belongs to no variant and has no rule.
const _core = {
  'contracts',
  'capabilities',
  'geometry',
  'board',
  'engine',
  'shared',
};
const _domainFolders = {
  'contracts': {'contracts', 'shared'},
  'capabilities': {'contracts', 'capabilities', 'shared'},
  'geometry': {'contracts', 'capabilities', 'geometry', 'shared'},
  'board': {'contracts', 'capabilities', 'geometry', 'board', 'shared'},
  'engine': {
    'contracts',
    'capabilities',
    'geometry',
    'board',
    'engine',
    'shared',
  },
  'shared': _core,
};
final _variantFolder = RegExp(r'^variants/[^/]+$');

/// The folders [folder] may import, or null when it has no rule.
Set<String>? _allowedFor(String folder) => _variantFolder.hasMatch(folder)
    ? {..._core, folder}
    : _domainFolders[folder];

// Dart libraries the inner layers may not import (§3.4).
const _forbiddenInDomain = {
  'dart:io',
  'dart:convert',
  'dart:html',
  'dart:ui',
  'dart:ffi',
};
const _forbiddenInApplication = {'dart:io', 'dart:html', 'dart:ui', 'dart:ffi'};

final _directive = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

void main(List<String> args) {
  if (args.length > 1 || args.contains('-h') || args.contains('--help')) {
    stderr.writeln('Usage: dart check_imports.dart [repository root]');
    exitCode = 64;
    return;
  }
  final root = Directory(args.isEmpty ? '.' : args.first);
  final packages = _packages(root);
  final appPubspec = File('${root.path}/app/pubspec.yaml');
  final app = appPubspec.existsSync() ? _name(appPubspec) : null;
  final internal = {...packages.keys, ?app};

  final findings = <String>[];

  final advice = <String>[];
  var files = 0;
  for (final MapEntry(key: name, value: dir) in packages.entries) {
    final layer = _layers.indexOf(name);
    if (layer < 0) {
      findings.add(
        'MAP     ${_rel(root, dir.path)}/pubspec.yaml  package "$name" has '
        'no layer: add it to _layers in check_imports.dart',
      );
      continue;
    }
    final pubspec = File('${dir.path}/pubspec.yaml');
    for (final dependency in _dependencies(pubspec)) {
      final rule = _ruleFor(name, dependency, internal);
      if (rule != null) {
        findings.add(
          '$rule  ${_rel(root, pubspec.path)}  depends on "$dependency"',
        );
      }
    }
    final lib = Directory('${dir.path}/lib');
    if (!lib.existsSync()) continue;
    for (final file in _dartFiles(lib)) {
      files++;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final uri = _directive.firstMatch(lines[i])?.group(1);
        if (uri == null) continue;
        final where = '${_rel(root, file.path)}:${i + 1}';
        final rule = _escapesLib(lib, file, uri)
            ? 'ARC-02'
            : _importRule(name, uri, internal);
        if (rule != null) {
          findings.add('$rule  $where  imports $uri');
        } else if (name == 'domain') {
          final folderIssue = _folderIssue(lib, file, uri);
          if (folderIssue != null) advice.add('FOLDERS $where  $folderIssue');
        }
      }
    }
  }

  // ARC-05 in the app: only main may name the inner layers.
  final appLib = Directory('${root.path}/app/lib');
  if (appLib.existsSync()) {
    for (final file in _dartFiles(appLib)) {
      files++;
      if (_isMain(appLib, file)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final uri = _directive.firstMatch(lines[i])?.group(1);
        if (uri == null) continue;
        if (uri.startsWith('package:domain/') ||
            uri.startsWith('package:application/')) {
          findings.add(
            'ARC-05  ${_rel(root, file.path)}:${i + 1}  imports $uri '
            '(only main may; screens and widgets use the adapters)',
          );
        }
      }
    }
  }

  findings.forEach(stdout.writeln);
  // The folder order is a best-practice guideline, not a hard rule: only
  // layer imports are. It is reported as advice and never fails the check.
  for (final line in advice) {
    stdout.writeln('$line  (guideline)');
  }
  stdout.writeln(
    findings.isEmpty
        ? 'No violations in $files Dart files of ${packages.length} packages '
              '${appLib.existsSync() ? 'and the app' : ''}.'
        : '${findings.length} finding(s) in $files Dart files.',
  );
  stdout.writeln(
    'Not checked here: concrete classes named outside main, the contents of '
    'the application layer and variant conditionals in the '
    'engine. Review those by hand.',
  );
  exitCode = findings.isEmpty ? 0 : 1;
}

/// The packages under packages/, by their pubspec name.
Map<String, Directory> _packages(Directory root) {
  final dir = Directory('${root.path}/packages');
  if (!dir.existsSync()) return {};
  return {
    for (final package in dir.listSync().whereType<Directory>())
      if (File('${package.path}/pubspec.yaml').existsSync())
        _name(File('${package.path}/pubspec.yaml')) ?? '?': package,
  };
}

String? _name(File pubspec) => RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(pubspec.readAsStringSync())?.group(1);

/// The names directly under the top-level `dependencies:` key. A small
/// reader, enough for pubspec files written by hand or by `dart pub add`.
Set<String> _dependencies(File pubspec) {
  final names = <String>{};
  var inside = false;
  int? indent;
  for (final line in pubspec.readAsLinesSync()) {
    final trimmed = line.trimLeft();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final depth = line.length - trimmed.length;
    if (depth == 0) {
      inside = trimmed.startsWith('dependencies:');
      indent = null;
      continue;
    }
    if (!inside) continue;
    indent ??= depth;
    final key = RegExp(r'^([A-Za-z_]\w*):').firstMatch(trimmed);
    if (depth == indent && key != null) names.add(key.group(1)!);
  }
  return names;
}

/// The rule a package breaks by depending on [target], a package name.
String? _ruleFor(String package, String target, Set<String> internal) {
  if (target == package) return null;
  final layer = _layers.indexOf(package);
  if (internal.contains(target)) {
    final targetLayer = _layers.indexOf(target);
    // Unknown internal packages are the app, which is the outermost layer.
    return targetLayer >= 0 && targetLayer < layer ? null : 'ARC-01';
  }
  return switch (package) {
    'domain' => 'ARC-02',
    'application' => target == 'flutter' ? 'ARC-05' : 'ARC-03',
    _ => null,
  };
}

/// Whether [uri], imported by [file], is a relative path that leaves the
/// package's [lib] folder, for example into another package or a tool. No
/// package reaches another one by path.
bool _escapesLib(Directory lib, File file, String uri) {
  if (uri.startsWith('dart:') || uri.startsWith('package:')) return false;
  final target = file.absolute.uri.resolve(uri).normalizePath().path;
  final root = lib.absolute.uri.normalizePath().path;
  return !target.startsWith(root.endsWith('/') ? root : '$root/');
}

/// The rule a file in [package] breaks by importing [uri].
String? _importRule(String package, String uri, Set<String> internal) {
  if (uri.startsWith('dart:')) {
    if (package == 'domain' && _forbiddenInDomain.contains(uri)) {
      return 'ARC-02';
    }
    if (package == 'application' && _forbiddenInApplication.contains(uri)) {
      return 'ARC-05';
    }
    return null;
  }
  if (!uri.startsWith('package:')) return null;
  final target = uri.substring('package:'.length).split('/').first;
  return _ruleFor(package, target, internal);
}

/// Why an import inside the domain breaks the folder order, or null.
String? _folderIssue(Directory lib, File file, String uri) {
  final from = _folderOf(lib, file.absolute.uri);
  if (from == null) return null; // A library entry file at lib/'s top.
  final Uri target;
  if (uri.startsWith('package:domain/')) {
    target = lib.absolute.uri.resolve(uri.substring('package:domain/'.length));
  } else if (!uri.contains(':')) {
    target = file.absolute.uri.resolve(uri);
  } else {
    return null;
  }
  final to = _folderOf(lib, target);
  if (to == null || to == from) return null;
  final allowed = _allowedFor(from);
  if (allowed == null) {
    return 'folder "$from" has no import rule: add it to _domainFolders';
  }
  return allowed.contains(to) ? null : '$from preferably does not import $to';
}

/// The domain folder a file belongs to: its first segment under lib/. A
/// file at lib/'s top (such as lib/engine.dart) stands for the folder it
/// names; a file elsewhere has none.
String? _folderOf(Directory lib, Uri file) {
  final base = lib.absolute.uri.path;
  final path = file.path;
  if (!path.toLowerCase().startsWith(base.toLowerCase())) return null;
  final segments = path.substring(base.length).split('/')
    ..removeWhere((s) => s.isEmpty);
  if (segments.isEmpty) return null;
  if (segments.length == 1) {
    final name = segments.single.replaceAll('.dart', '');
    return _domainFolders.containsKey(name) ? name : null;
  }
  if (segments.first == 'variants') {
    return segments.length > 2 ? 'variants/${segments[1]}' : 'variants';
  }
  return segments.first;
}

/// Whether [file] is the app's composition root, lib/main.dart.
bool _isMain(Directory lib, File file) =>
    file.absolute.uri.normalizePath().path.toLowerCase() ==
    lib.absolute.uri.resolve('main.dart').normalizePath().path.toLowerCase();

Iterable<File> _dartFiles(Directory dir) => dir
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

String _rel(Directory root, String path) {
  final base = '${root.absolute.path.replaceAll('\\', '/')}/';
  final normalized = File(path).absolute.path.replaceAll('\\', '/');
  return normalized.toLowerCase().startsWith(base.toLowerCase())
      ? normalized.substring(base.length)
      : normalized;
}
