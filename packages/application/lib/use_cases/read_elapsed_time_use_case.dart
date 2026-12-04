import 'package:domain/capabilities/i_timed.dart';

import '../i_use_case.dart';
import '../ports/i_active_match.dart';
import 'current_match_request.dart';

/// Reads the active match's playing time now, paused time excluded.
///
/// A query for a screen whose clock ticks between moves: it reads only the
/// time, so a tick copies no game state, which `ReadMatchUseCase` does for
/// a whole snapshot. It depends on `ITimed` alone (Interface Segregation),
/// which every session has, so one class reads the time of a match of any
/// variant. `main` leaves it out of the logging aspect: a read once a
/// second would only fill the log.
final class ReadElapsedTimeUseCase
    implements IUseCase<CurrentMatchRequest, Duration> {
  /// Creates the query over the match [_match] holds.
  const ReadElapsedTimeUseCase(this._match);

  final IActiveMatch<ITimed> _match;

  @override
  Future<Duration> execute(CurrentMatchRequest input) async =>
      _match.current.elapsed;
}
