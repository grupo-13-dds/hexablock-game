// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get back => 'Atrás';

  @override
  String get pause => 'Pausa';

  @override
  String get undo => 'Deshacer';

  @override
  String get redo => 'Rehacer';

  @override
  String get reload => 'Recargar';

  @override
  String get loading => 'Cargando';

  @override
  String get loadingApp => 'Cargando HexaBlock';

  @override
  String get scoreLabel => 'PUNTOS';

  @override
  String get bestLabel => 'MEJOR';

  @override
  String get timeLabel => 'TIEMPO';

  @override
  String get movesLabel => 'MOVIMIENTOS';

  @override
  String bestScore(String score) {
    return 'Mejor: $score';
  }

  @override
  String timeOf(String time) {
    return 'Tiempo: $time';
  }

  @override
  String streak(int count) {
    return 'Racha $count';
  }

  @override
  String get comboNice => '¡Bien!';

  @override
  String get comboGreat => '¡Genial!';

  @override
  String get comboSuperb => '¡Increíble!';

  @override
  String get newGame => 'Nueva partida';

  @override
  String get keepPlaying => 'Seguir jugando';

  @override
  String get youWin => '¡Ganaste!';

  @override
  String levelComplete(String level) {
    return '¡$level completado!';
  }

  @override
  String get menu => 'Menú';

  @override
  String get noMovesLeft => 'No quedan movimientos';

  @override
  String get playAgain => 'Jugar de nuevo';

  @override
  String get paused => 'En pausa';

  @override
  String get clockStops => 'El reloj se detiene mientras estás aquí.';

  @override
  String get resume => 'Continuar';

  @override
  String get restart => 'Reiniciar';

  @override
  String get backToMenu => 'Volver al menú';

  @override
  String get pointsShortOfBest => ' puntos por debajo de tu mejor marca';

  @override
  String get yourBestScore => 'Este es tu mejor puntaje';

  @override
  String starsOf(int earned, int total) {
    return '$earned de $total estrellas';
  }

  @override
  String get play => 'Jugar';

  @override
  String get games => 'Juegos';

  @override
  String get settings => 'Ajustes';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String get account => 'Cuenta';

  @override
  String get signedIn => 'Sesión iniciada';

  @override
  String get syncNote =>
      'Tus mejores marcas se sincronizan con tu cuenta cada vez que se guardan.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get createYourAccount => 'Crea tu cuenta';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signInPitch => 'Guarda tus récords y aparece en la clasificación.';

  @override
  String get email => 'Correo electrónico';

  @override
  String get emailHint => 'tu@ejemplo.com';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get usernameHint => 'Cómo te ven los demás en la clasificación';

  @override
  String get password => 'Contraseña';

  @override
  String get passwordHint => 'Tu contraseña';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get haveAccount => 'Ya tengo una cuenta';

  @override
  String get createAnAccount => 'Crear una cuenta';

  @override
  String get yourPlace => 'Tu lugar';

  @override
  String playerIsYou(String username) {
    return '$username (tú)';
  }

  @override
  String get chooseLevel => 'Elige un nivel';

  @override
  String levelsCompleted(int completed, int total) {
    return '$completed de $total completados';
  }

  @override
  String get levelGridHint =>
      'Gana un nivel para abrir el siguiente. Rapidez y precisión dan estrellas.';

  @override
  String levelLocked(int number) {
    return 'Nivel $number, bloqueado';
  }

  @override
  String levelNext(int number) {
    return 'Nivel $number, siguiente';
  }

  @override
  String levelWithStars(int number, num stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars estrellas',
      one: '1 estrella',
    );
    return 'Nivel $number, $_temp0';
  }

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String get levels => 'Niveles';

  @override
  String get previousLevels => 'Niveles anteriores';

  @override
  String get nextLevels => 'Niveles siguientes';

  @override
  String levelNumber(int number) {
    return 'Nivel $number';
  }

  @override
  String get turnLeft => 'Girar a la izquierda';

  @override
  String get turnRight => 'Girar a la derecha';

  @override
  String piecesPage(int page, int pages) {
    return 'Piezas, página $page de $pages';
  }

  @override
  String tilesOnBoard(String tiles) {
    return 'Fichas: $tiles';
  }

  @override
  String get noSlideLeft => 'No queda ningún deslizamiento: la partida terminó';

  @override
  String failure(String what, String error) {
    return '$what: $error';
  }

  @override
  String get matchNotStarted => 'No se pudo iniciar la partida';

  @override
  String get levelNotStarted => 'No se pudo iniciar el nivel';

  @override
  String get matchNotResumed => 'No se pudo reanudar la partida';

  @override
  String get levelNotResumed => 'No se pudo reanudar el nivel';

  @override
  String get matchNotPaused => 'No se pudo pausar la partida';

  @override
  String get levelNotPaused => 'No se pudo pausar el nivel';

  @override
  String get levelNotRestarted => 'No se pudo reiniciar el nivel';

  @override
  String get newGameNotStarted => 'No se pudo iniciar una nueva partida';

  @override
  String get pieceNotPlaced => 'No se pudo colocar la pieza';

  @override
  String get pieceNotTakenBack => 'No se pudo deshacer la pieza';

  @override
  String get pieceNotPlacedAgain => 'No se pudo volver a colocar la pieza';

  @override
  String get slideNotPlayed => 'No se pudo hacer el deslizamiento';

  @override
  String get slideNotTakenBack => 'No se pudo deshacer el deslizamiento';

  @override
  String get slideNotPlayedAgain => 'No se pudo repetir el deslizamiento';

  @override
  String get matchNotGoingOn => 'La partida no pudo continuar';

  @override
  String get music => 'Música';

  @override
  String get soundEffects => 'Efectos de sonido';

  @override
  String get visualEffects => 'Efectos visuales';

  @override
  String get visualEffectsDetail => 'Brillos y decoraciones en movimiento';

  @override
  String get gestureHelp => 'Ayuda de gestos';

  @override
  String get gestureHelpDetail =>
      'Una mano muestra cómo jugar si no tocas la pantalla por unos segundos';

  @override
  String get language => 'Idioma';

  @override
  String get phoneLanguage => 'Teléfono';

  @override
  String get credits => 'Créditos';

  @override
  String get licenses => 'Licencias';

  @override
  String get creditLook =>
      'Diseño: propio, inspirado en juegos del estilo de Block Blast.';

  @override
  String get creditSounds =>
      'Sonidos y música: compuestos y sintetizados por el equipo con Claude (IA), sin muestras de otras fuentes.';

  @override
  String get creditFonts => 'Fuentes: Fredoka y Nunito (Open Font License).';

  @override
  String get creditTranslation =>
      'Textos en español: escritos por el equipo con Claude (IA).';

  @override
  String get creditLibraries =>
      'Traducciones: flutter_localizations de Flutter y el paquete intl (licencia BSD).';

  @override
  String get dragPieceOntoBoard => 'Arrastra una pieza al tablero';

  @override
  String get swipeSixDirections =>
      'Desliza en cualquiera de las seis direcciones';

  @override
  String get dragPieceIntoPlace => 'Arrastra la pieza a su lugar';

  @override
  String get accountSignedIn => 'Sesión iniciada.';

  @override
  String get accountSignedOut => 'Sesión cerrada.';

  @override
  String get somethingWentWrong => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get serverUnreachable =>
      'No se puede conectar con el servidor. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get wrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get serverProblem =>
      'El servidor tuvo un problema. Inténtalo más tarde.';

  @override
  String get detailsRefused =>
      'El servidor rechazó estos datos. Revísalos e inténtalo de nuevo.';

  @override
  String get emailTaken => 'Ese correo ya está registrado.';

  @override
  String get usernameTaken => 'Ese nombre de usuario ya está en uso.';

  @override
  String get weakPassword => 'La contraseña es demasiado corta.';

  @override
  String get invalidEmail => 'Ese correo no es válido.';

  @override
  String get invalidUsername =>
      'Ese nombre de usuario no es válido: usa de 3 a 20 letras, números o guiones bajos.';

  @override
  String get noScoresYet => 'Aún no hay puntajes.';

  @override
  String get overall => 'General';

  @override
  String get rankingUnreadable =>
      'No se pudo leer la clasificación. Inténtalo más tarde.';

  @override
  String get endless => 'Sin fin';

  @override
  String get bestStat => 'Mejor';

  @override
  String get goalStat => 'Meta';

  @override
  String get everyLevelWon => 'Todos los niveles ganados';

  @override
  String nextLevelStatus(int number) {
    return 'Siguiente: nivel $number';
  }

  @override
  String get levelStat => 'Nivel';

  @override
  String levelOf(int reached, int total) {
    return '$reached de $total';
  }

  @override
  String get starsStat => 'Estrellas';
}
