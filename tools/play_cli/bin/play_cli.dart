// TEMPORARY(cli): see docs/TEMPORARY.md
import 'dart:io';

import 'package:play_cli/fit_screen.dart';
import 'package:play_cli/lines_screen.dart';
import 'package:play_cli/merge_screen.dart';

/// Temporary terminal front end: a menu over the four HexaBlock games.
///
/// Usage: `dart run bin/play_cli.dart [--seed N]`.
void main(List<String> args) {
  final seedAt = args.indexOf('--seed');
  int? seed;
  if (seedAt >= 0) {
    seed = seedAt + 1 < args.length ? int.tryParse(args[seedAt + 1]) : null;
    if (seed == null) {
      stderr.writeln('--seed needs a whole number, for example --seed 42.');
      exitCode = 64;
      return;
    }
  }
  final base = seed ?? DateTime.now().millisecondsSinceEpoch;
  var played = 0;
  String? read() => stdin.readLineSync();

  while (true) {
    stdout.write(
      '\nHexaBlock play (temporary)\n'
      '  1 Lines\n  2 Merge\n  3 Sort\n  4 Fit\n  q Quit\n> ',
    );
    final choice = read()?.trim().toLowerCase();
    if (choice == null || choice == 'q') return;
    switch (choice) {
      case '1':
        playLines(base + played++, read, stdout);
      case '2':
        playMerge(base + played++, read, stdout);
      case '3':
        stdout.writeln('Sort: not implemented yet.');
      case '4':
        playFit(read, stdout);
      default:
        stdout.writeln('Choose 1, 2, 3, 4 or q.');
    }
  }
}
