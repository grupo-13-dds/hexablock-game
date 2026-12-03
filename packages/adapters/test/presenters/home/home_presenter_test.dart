import 'package:adapters/presenters/home/home_presenter.dart';
import 'package:adapters/presenters/home/home_view_model.dart';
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
      final store = _FakeSettingsStore(const AppSettings(muted: true));
      final view = _FakeHomeView();
      final presenter = HomePresenter(store.load, store.save, view);

      // Act
      await presenter.feature('merge');

      // Assert
      expect(
        [store.kept.featured, store.kept.muted, view.shown.last.featured],
        [const GameId('merge'), true, 'merge'],
      );
    });
  });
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
