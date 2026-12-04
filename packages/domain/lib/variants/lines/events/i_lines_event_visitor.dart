import 'lines_cleared.dart';
import 'lines_piece_placed.dart';
import 'tray_refilled.dart';

/// One reaction per kind of Lines event.
///
/// Visitor pattern: the visitor. An observer that turns a move's events into
/// something else (animation steps, sounds) implements it, and each event
/// picks its method through `ILinesEvent.accept`.
abstract interface class ILinesEventVisitor {
  /// Reacts to a piece placed from the tray.
  void visitPiecePlaced(LinesPiecePlaced event);

  /// Reacts to complete lines removed.
  void visitCleared(LinesCleared event);

  /// Reacts to a new tray dealt.
  void visitTrayRefilled(TrayRefilled event);
}
