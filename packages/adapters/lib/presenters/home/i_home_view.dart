import 'home_view_model.dart';

/// The home screen, as its presenter sees it.
abstract interface class IHomeView {
  /// Shows [viewModel].
  void show(HomeViewModel viewModel);
}
