import 'dart:async';

import 'package:adapters/presenters/home/featured_card_view.dart';
import 'package:adapters/presenters/home/featured_stat_view.dart';
import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/home_view_model.dart';
import 'package:adapters/presenters/home/i_featured_card.dart';
import 'package:adapters/presenters/home/i_home_view.dart';
import 'package:application/i_use_case.dart';
import 'package:application/use_cases/app_settings.dart';
import 'package:application/use_cases/current_settings_request.dart';
import 'package:domain/shared/game_id.dart';
import 'package:test/test.dart';

void main() {
  group('HomePresenter', () {
    test('should_keep_and_show_the_game_when_it_is_picked', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(const AppSettings(musicMuted: true));
      final view = _FakeHomeView();
      final presenter = HomePresenter(store.load, store.save, view);

      // Act
      await presenter.feature('merge');

      // Assert
      expect(
        [store.kept.featured, store.kept.musicMuted, view.shown.last.featured],
        [const GameId('merge'), true, 'merge'],
      );
    });

    test('should_show_loading_then_stats_when_game_has_a_card', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        const AppSettings(featured: GameId('lines')),
      );
      final view = _FakeHomeView();
      final presenter = HomePresenter(
        store.load,
        store.save,
        view,
        cards: {'lines': _FakeFixedCard(_best)},
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [for (final shown in view.shown) shown.card.loaded],
        [false, true],
      );
      expect(view.shown.last.card.stats.single.value, '120');
    });

    test('should_show_an_empty_card_when_game_has_no_card', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        const AppSettings(featured: GameId('sort')),
      );
      final view = _FakeHomeView();
      final presenter = HomePresenter(store.load, store.save, view);

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [view.shown.last.card.loaded, view.shown.last.card.stats],
        [true, isEmpty],
      );
    });

    test('should_show_an_empty_card_when_reading_the_card_fails', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        const AppSettings(featured: GameId('lines')),
      );
      final view = _FakeHomeView();
      final presenter = HomePresenter(
        store.load,
        store.save,
        view,
        cards: {'lines': _FakeFailingCard()},
      );

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [view.shown.last.card.loaded, view.shown.last.card.stats],
        [true, isEmpty],
      );
    });

    test('should_keep_the_stats_when_the_same_game_is_read_again', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        const AppSettings(featured: GameId('lines')),
      );
      final view = _FakeHomeView();
      final presenter = HomePresenter(
        store.load,
        store.save,
        view,
        cards: {'lines': _FakeFixedCard(_best)},
      );
      await presenter.refresh();

      // Act
      await presenter.refresh();

      // Assert
      expect(
        [for (final shown in view.shown) shown.card.loaded],
        [false, true, true],
      );
    });

    test('should_drop_a_late_card_when_player_featured_another_game', () async {
      // Rule: APP-01.
      // Arrange
      final store = _FakeSettingsStore(
        const AppSettings(featured: GameId('lines')),
      );
      final view = _FakeHomeView();
      final slow = _FakeSlowCard();
      final presenter = HomePresenter(
        store.load,
        store.save,
        view,
        cards: {'lines': slow, 'merge': _FakeFixedCard(_best)},
      );
      final first = presenter.refresh();
      await Future<void>.delayed(Duration.zero);
      await presenter.feature('merge');

      // Act
      slow.finish();
      await first;

      // Assert
      expect(
        [view.shown.last.featured, view.shown.last.card.loaded],
        ['merge', true],
      );
    });
  });
}

const _best = FeaturedCardView(
  status: 'Endless',
  stats: [FeaturedStatView(label: 'Best', value: '120', record: true)],
);

/// A card that is read at once.
final class _FakeFixedCard implements IFeaturedCard {
  _FakeFixedCard(this._view);

  final FeaturedCardView _view;

  @override
  Future<FeaturedCardView> read() async => _view;
}

/// A card whose reading fails.
final class _FakeFailingCard implements IFeaturedCard {
  @override
  Future<FeaturedCardView> read() async => throw StateError('no progress');
}

/// A card read only when the test calls [finish].
final class _FakeSlowCard implements IFeaturedCard {
  final Completer<FeaturedCardView> _done = Completer();

  void finish() => _done.complete(_best);

  @override
  Future<FeaturedCardView> read() => _done.future;
}

/// Writes down every view model it is shown.
final class _FakeHomeView implements IHomeView {
  final List<HomeViewModel> shown = [];

  @override
  void show(HomeViewModel viewModel) => shown.add(viewModel);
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
