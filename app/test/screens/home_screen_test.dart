import 'dart:async';

import 'package:adapters/presenters/home/featured_card_view.dart';
import 'package:adapters/presenters/home/featured_stat_view.dart';
import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/i_featured_card.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:domain/shared/game_id.dart';
import 'package:domain/shared/optional.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/screens/home_screen.dart';
import 'package:hexablock/theme/game_theme.dart';
import 'package:hexablock/widgets/game_entry.dart';

/// Opens the home screen on two games and one still being built, with its
/// settings kept in [store], its visual effects off so its floor stands
/// still and the screen settles; each game's card comes from [cards].
Future<void> _openHome(
  WidgetTester tester,
  _FakeSettingsStore store, {
  Map<String, IFeaturedCard> cards = const {},
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(
        look: GameTheme.neonArcade.withEffects(ValueNotifier(false)),
        presenterFor: (view) => HomePresenter(
          store.load,
          store.save,
          view,
          fallback: _first,
          cards: cards,
        ),
        games: [
          GameEntry(
            id: 'lines',
            title: 'Hexa Lines',
            color: Colors.blue,
            open: (context) => const Text('Lines opened'),
          ),
          GameEntry(
            id: 'merge',
            title: 'Hexa Merge',
            color: Colors.orange,
            open: (context) => const Text('Merge opened'),
          ),
        ],
        comingSoon: const ['Hexa Sort'],
        settings: (_) => const Text('Settings opened'),
      ),
    ),
  );
  await tester.pump();
}

/// The featured card's title naming [title].
Finder _featuredTitle(String title) => find.descendant(
  of: find.byKey(const Key('featured-title')),
  matching: find.text(title),
  matchRoot: true,
);

void main() {
  group('HomeScreen', () {
    testWidgets('should_show_the_suite_name_and_every_game_when_it_opens', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      // Act
      await _openHome(tester, _FakeSettingsStore(const AppSettings()));

      // Assert
      expect(
        [
          find.text('HexaBlock Suite'),
          find.byKey(const Key('tile-lines')),
          find.byKey(const Key('tile-merge')),
          find.byKey(const Key('soon-Hexa Sort')),
        ].map((found) => found.evaluate().length),
        [1, 1, 1, 1],
      );
    });

    testWidgets('should_feature_the_kept_game_when_it_opens', (tester) async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        AppSettings(featured: const Optional.of(_merge)),
      );

      // Act
      await _openHome(tester, store);

      // Assert
      expect(_featuredTitle('Hexa Merge'), findsOneWidget);
    });

    testWidgets('should_feature_and_keep_a_game_when_its_tile_is_tapped', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings());
      await _openHome(tester, store);

      // Act
      await tester.tap(find.byKey(const Key('tile-merge')));
      await tester.pump();

      // Assert
      expect(
        [
          _featuredTitle('Hexa Merge').evaluate().length,
          _featuredIn(store.kept),
        ],
        [1, _merge],
      );
    });

    testWidgets('should_keep_every_tile_in_place_when_a_game_is_featured', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openHome(tester, _FakeSettingsStore(const AppSettings()));
      final before = tester.getCenter(find.byKey(const Key('tile-merge')));

      // Act
      await tester.tap(find.byKey(const Key('tile-merge')));
      await tester.pump();

      // Assert
      expect(tester.getCenter(find.byKey(const Key('tile-merge'))), before);
    });

    testWidgets('should_open_the_featured_game_when_play_is_pressed', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openHome(tester, _FakeSettingsStore(const AppSettings()));

      // Act
      await tester.tap(find.byKey(const Key('play')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Lines opened'), findsOneWidget);
    });

    testWidgets('should_stay_on_the_menu_when_a_coming_soon_game_is_tapped', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      await _openHome(tester, _FakeSettingsStore(const AppSettings()));

      // Act
      await tester.tap(find.byKey(const Key('soon-Hexa Sort')));
      await tester.pumpAndSettle();

      // Assert
      expect(_featuredTitle('Hexa Lines'), findsOneWidget);
    });

    testWidgets('should_open_settings_when_settings_tab_is_tapped', (
      tester,
    ) async {
      // Rule: APP-10.
      // Arrange
      await _openHome(tester, _FakeSettingsStore(const AppSettings()));

      // Act
      await tester.tap(find.byKey(const Key('settings')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Settings opened'), findsOneWidget);
    });

    testWidgets('should_show_a_skeleton_then_the_stats_when_card_is_read', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final card = _FakeSlowCard();
      await _openHome(
        tester,
        _FakeSettingsStore(const AppSettings()),
        cards: {'lines': card},
      );
      final whileLoading = find.byKey(const Key('skeleton')).evaluate().length;

      // Act
      card.finish();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Assert
      expect(
        [
          whileLoading,
          find.text('4096').evaluate().length,
          find.text('ENDLESS').evaluate().length,
        ],
        [1, 1, 1],
      );
    });

    testWidgets('should_read_the_card_again_when_player_comes_back', (
      tester,
    ) async {
      // Rule: APP-04.
      // Arrange
      final card = _FakeCountingCard();
      await _openHome(
        tester,
        _FakeSettingsStore(const AppSettings()),
        cards: {'lines': card},
      );
      await tester.tap(find.byKey(const Key('play')));
      await tester.pumpAndSettle();

      // Act
      Navigator.of(tester.element(find.text('Lines opened'))).pop();
      await tester.pumpAndSettle();

      // Assert
      expect(card.reads, 2);
    });

    testWidgets('should_read_the_card_again_when_settings_closes', (
      tester,
    ) async {
      // Rule: APP-01.
      // Arrange
      final card = _FakeCountingCard();
      await _openHome(
        tester,
        _FakeSettingsStore(const AppSettings()),
        cards: {'lines': card},
      );
      await tester.tap(find.byKey(const Key('settings')));
      await tester.pumpAndSettle();

      // Act
      Navigator.of(tester.element(find.text('Settings opened'))).pop();
      await tester.pumpAndSettle();

      // Assert
      expect(card.reads, 2);
    });
  });
}

const _merge = GameId('merge');

/// A card that counts how many times it is read.
final class _FakeCountingCard implements IFeaturedCard {
  int reads = 0;

  @override
  Future<FeaturedCardView> read() async {
    reads++;
    return const FeaturedCardView(status: 'Endless', stats: []);
  }
}

/// A card read only when the test calls [finish].
final class _FakeSlowCard implements IFeaturedCard {
  final Completer<FeaturedCardView> _done = Completer();

  void finish() => _done.complete(
    const FeaturedCardView(
      status: 'Endless',
      stats: [FeaturedStatView(label: 'Best', value: '4096', record: true)],
    ),
  );

  @override
  Future<FeaturedCardView> read() => _done.future;
}

/// The settings kept in memory, behind the load and save use cases.
final class _FakeSettingsStore {
  _FakeSettingsStore(this.kept);

  AppSettings kept;

  late final IUseCase<CurrentSettingsRequest, AppSettings> load = _FakeLoad(
    this,
  );
  late final IUseCase<AppSettings, AppSettings> save = _FakeSave(this);
}

/// Reads the store's settings.
final class _FakeLoad implements IUseCase<CurrentSettingsRequest, AppSettings> {
  _FakeLoad(this._store);

  final _FakeSettingsStore _store;

  @override
  Future<AppSettings> execute(CurrentSettingsRequest input) async =>
      _store.kept;
}

/// Writes the store's settings.
final class _FakeSave implements IUseCase<AppSettings, AppSettings> {
  _FakeSave(this._store);

  final _FakeSettingsStore _store;

  @override
  Future<AppSettings> execute(AppSettings input) async => _store.kept = input;
}

/// The game [settings] feature, or an id no game has when none is picked.
GameId _featuredIn(AppSettings settings) => settings.featured.fold(
  some: (game) => game,
  none: () => const GameId('none'),
);

/// The game featured before the player picks one.
const _first = GameId('lines');
