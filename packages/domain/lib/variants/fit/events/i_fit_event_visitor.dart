import 'fit_piece_placed.dart';
import 'fit_slot_refilled.dart';

/// One reaction per kind of Fit event.
///
/// Visitor pattern: the visitor. An observer that turns a move's events into
/// something else (animation steps, sounds) implements it, and each event
/// picks its method through `IFitEvent.accept`.
abstract interface class IFitEventVisitor {
  /// Reacts to a piece placed from the tray.
  void visitPiecePlaced(FitPiecePlaced event);

  /// Reacts to a tray slot given the level's next piece.
  void visitSlotRefilled(FitSlotRefilled event);
}
