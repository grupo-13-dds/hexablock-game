import 'package:domain/shared/progress.dart';

/// The output of `SaveProgressUseCase`: the progress after the play.
final class ProgressResponse {
  /// Creates the response.
  const ProgressResponse(this.progress, {required this.improved});

  /// The saved progress after the play.
  final Progress progress;

  /// Whether the play changed the progress, such as a new high score.
  final bool improved;

  @override
  String toString() => 'ProgressResponse(improved: $improved)';
}
