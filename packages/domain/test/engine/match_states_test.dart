import 'dart:io';

import 'package:domain/engine/outcome.dart';
import 'package:domain/engine/states/game_over_state.dart';
import 'package:domain/engine/states/i_match_state.dart';
import 'package:domain/engine/states/menu_state.dart';
import 'package:domain/engine/states/paused_state.dart';
import 'package:domain/engine/states/playing_state.dart';
import 'package:domain/engine/states/resolving_state.dart';
import 'package:domain/engine/states/victory_state.dart';
import 'package:test/test.dart';

void main() {
  group('MenuState', () {
    const IMatchState<int> state = MenuState<int>();

    test('should_start_playing_when_started', () {
      expect(state.start(), isA<PlayingState<int>>());
    });

    test('should_refuse_everything_else_when_not_started', () {
      expect(state.beginTurn(), isNull);
      expect(state.pause(), same(state));
      expect(state.resume(), same(state));
      expect(state.allowsUndo, isFalse);
      expect(state.refusalReason, 'the match has not started');
    });
  });

  group('PlayingState', () {
    const IMatchState<int> state = PlayingState<int>();

    test('should_resolve_a_turn_when_a_move_begins', () {
      expect(state.beginTurn(), isA<ResolvingState<int>>());
    });

    test('should_pause_when_paused', () {
      expect(state.pause(), isA<PausedState<int>>());
    });

    test('should_refuse_start_and_resume_when_already_running', () {
      expect(state.start(), same(state));
      expect(state.resume(), same(state));
      expect(state.refusalReason, 'the match is already running');
    });

    test('should_allow_undo_and_keep_playing_when_a_move_is_undone', () {
      expect(state.allowsUndo, isTrue);
      expect(state.afterUndo(), isA<PlayingState<int>>());
    });
  });

  group('ResolvingState', () {
    const IMatchState<int> state = ResolvingState<int>();

    test('should_land_by_outcome_when_the_turn_ends', () {
      expect(state.endTurn(Outcome.playing), isA<PlayingState<int>>());
      expect(state.endTurn(Outcome.won), isA<VictoryState<int>>());
      expect(state.endTurn(Outcome.lost), isA<GameOverState<int>>());
    });

    test('should_refuse_everything_when_a_turn_is_being_resolved', () {
      expect(state.beginTurn(), isNull);
      expect(state.start(), same(state));
      expect(state.pause(), same(state));
      expect(state.resume(), same(state));
      expect(state.allowsUndo, isFalse);
      expect(state.refusalReason, 'a turn is being resolved');
    });
  });

  group('PausedState', () {
    const IMatchState<int> state = PausedState<int>();

    test('should_play_again_when_resumed', () {
      expect(state.resume(), isA<PlayingState<int>>());
    });

    test('should_refuse_the_rest_when_paused', () {
      expect(state.beginTurn(), isNull);
      expect(state.pause(), same(state));
      expect(state.start(), same(state));
      expect(state.allowsUndo, isFalse);
      expect(state.refusalReason, 'the match is paused');
    });
  });

  group('VictoryState', () {
    const IMatchState<int> state = VictoryState<int>();

    test('should_refuse_everything_when_the_match_is_won', () {
      expect(state.beginTurn(), isNull);
      expect(state.start(), same(state));
      expect(state.pause(), same(state));
      expect(state.resume(), same(state));
      expect(state.allowsUndo, isFalse);
      expect(state.refusalReason, 'the match is over');
    });
  });

  group('GameOverState', () {
    const IMatchState<int> state = GameOverState<int>();

    test('should_allow_undo_and_play_again_when_a_move_is_undone', () {
      expect(state.allowsUndo, isTrue);
      expect(state.afterUndo(), isA<PlayingState<int>>());
    });

    test('should_refuse_the_rest_when_the_match_is_lost', () {
      expect(state.beginTurn(), isNull);
      expect(state.start(), same(state));
      expect(state.pause(), same(state));
      expect(state.resume(), same(state));
      expect(state.refusalReason, 'the match is over');
    });
  });

  test('should_name_no_concrete_state_when_the_engine_source_is_read', () {
    // Arrange
    final source = File('lib/engine/game_engine.dart').readAsStringSync();

    // Act
    final named = [
      'MenuState',
      'PlayingState',
      'ResolvingState',
      'PausedState',
      'VictoryState',
      'GameOverState',
    ].where(source.contains);

    // Assert
    expect(named, isEmpty);
  });
}
