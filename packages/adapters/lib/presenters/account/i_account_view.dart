import 'account_view_model.dart';

/// A screen or widget that shows who is signed in on this device.
///
/// The account presenter's output port, as `ILevelGridView` is the level
/// grid's: `AccountPresenter` calls [show], and the view only draws what it
/// is given. Observer pattern: the observer; the presenter is its subject.
abstract interface class IAccountView {
  /// Draws [viewModel], replacing what was shown.
  void show(AccountViewModel viewModel);
}
