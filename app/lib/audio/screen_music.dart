import 'package:adapters/presenters/i_audio_facade.dart';
import 'package:adapters/presenters/music_track.dart';
import 'package:flutter/widgets.dart';

/// Plays each screen's own music while that screen is the one shown.
///
/// The music changes with the context (APP-10): `main` wraps each screen
/// with [play] and the track of its context, the menus' or Fit's levels',
/// so no code switches on the game. A screen's track starts when the screen
/// opens and again when the player comes back to it, so leaving a game
/// brings back the menu's music. Lines and Merge are not wrapped: a match
/// of theirs can reopen paused, so their presenter starts the track once it
/// has read the match, lowered when it is paused. [routes] goes to the
/// app's navigator, which tells each screen when it is shown.
final class ScreenMusic {
  /// Creates the music of the screens, played on [_audio].
  ScreenMusic(this._audio);

  final IAudioFacade _audio;

  /// Tells each wrapped screen when it is covered or shown again.
  final RouteObserver<ModalRoute<void>> routes = RouteObserver();

  /// [screen], playing [track] whenever it is the screen shown.
  Widget play(MusicTrack track, Widget screen) =>
      _MusicOf(track: track, audio: _audio, routes: routes, child: screen);
}

/// Plays [track] when its route is pushed or shown again.
final class _MusicOf extends StatefulWidget {
  const _MusicOf({
    required this.track,
    required this.audio,
    required this.routes,
    required this.child,
  });

  final MusicTrack track;
  final IAudioFacade audio;
  final RouteObserver<ModalRoute<void>> routes;
  final Widget child;

  @override
  State<_MusicOf> createState() => _MusicOfState();
}

final class _MusicOfState extends State<_MusicOf> implements RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context) case final route?) {
      widget.routes.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    widget.routes.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() => widget.audio.playMusic(widget.track);

  @override
  void didPopNext() => widget.audio.playMusic(widget.track);

  @override
  void didPop() {}

  @override
  void didPushNext() {}

  @override
  Widget build(BuildContext context) => widget.child;
}
