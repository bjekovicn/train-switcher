import '/app/audio/domain/entities/game_sound.dart';

/// What a locomotive needs to unlock. Any one [UnlockWay] of a locomotive is enough.
enum UnlockKind {
  /// Passengers brought home, in all games.
  passengers,

  /// Games played.
  games,

  /// Top speed ever reached (km/h).
  topKmh,

  /// Tunnels ridden through, in all games.
  tunnels,

  /// Stars from daily missions (counted, never spent).
  stars,

  /// Day 7 of the daily reward was taken once (1 = yes).
  week,

  /// Every other locomotive with a milestone is unlocked.
  others,

  /// Junction chapters with every level cleared.
  junction,
}

class UnlockWay {
  const UnlockWay(this.kind, this.goal);

  final UnlockKind kind;
  final int goal;
}

/// A station announcement in the country's language, spoken by the phone's own voice.
class Announcement {
  const Announcement(this.language, this.departing, this.nextStation);

  /// BCP 47 tag, for example `fr-FR`.
  final String language;
  final String departing;
  final String nextStation;
}

/// The locomotives of the garage (Faza C, Nick 6.12.). They change only the look, the horn, the announcement and
/// the start speed, never the rules or the points. A start speed is the same as a few taps on the speedometer, which
/// every player can do, so the leaderboard stays fair; the tutorial always starts at the normal speed.
/// Names are generic: no real train, brand or company names and no logos (Soko is the one exception, Nick 6.12.).
enum Locomotive {
  classic(GameSound.horn),
  steam(GameSound.hornSteam, unlock: [UnlockWay(UnlockKind.passengers, 1000)]),
  diesel(GameSound.hornDiesel, unlock: [UnlockWay(UnlockKind.games, 25)]),
  electric(GameSound.hornElectric, unlock: [UnlockWay(UnlockKind.topKmh, 150)]),
  soko(GameSound.hornSoko, country: 'rs', startKmh: 20, unlock: [UnlockWay(UnlockKind.topKmh, 200)]),
  night(GameSound.hornNight, unlock: [UnlockWay(UnlockKind.tunnels, 25)]),
  streamliner(
    GameSound.hornStreamliner,
    country: 'gb',
    unlock: [UnlockWay(UnlockKind.stars, 20)],
    announcement: Announcement(
      'en-GB',
      'The train is now departing. Please stand clear of the doors.',
      'The next station is coming up. Please mind the step.',
    ),
  ),
  usa(
    GameSound.hornUsa,
    country: 'us',
    unlock: [UnlockWay(UnlockKind.passengers, 5000)],
    announcement: Announcement(
      'en-US',
      'All aboard! The train is now departing.',
      'Next stop coming up. Please watch your step.',
    ),
  ),
  turkey(
    GameSound.hornTurkey,
    country: 'tr',
    startKmh: 30,
    unlock: [UnlockWay(UnlockKind.passengers, 10000)],
    announcement: Announcement(
      'tr-TR',
      'Sayın yolcularımız, trenimiz hareket etmek üzeredir.',
      'Bir sonraki durak yaklaşıyor. İnmeye hazırlanın.',
    ),
  ),
  swiss(
    GameSound.hornSwiss,
    country: 'ch',
    unlock: [UnlockWay(UnlockKind.stars, 40)],
    announcement: Announcement(
      'de-CH',
      'Bitte einsteigen. Der Zug fährt gleich ab.',
      'Nächster Halt. Bitte in Fahrtrichtung aussteigen.',
    ),
  ),
  austrian(
    GameSound.hornAustrian,
    country: 'at',
    startKmh: 30,
    unlock: [UnlockWay(UnlockKind.games, 75)],
    announcement: Announcement(
      'de-AT',
      'Grüß Gott! Bitte einsteigen, der Zug fährt ab.',
      'Nächster Halt. Bitte rechtzeitig zum Ausstieg begeben.',
    ),
  ),
  german(
    GameSound.hornGerman,
    country: 'de',
    startKmh: 30,
    unlock: [UnlockWay(UnlockKind.games, 120)],
    announcement: Announcement(
      'de-DE',
      'Bitte einsteigen und Türen schließen. Der Zug fährt ab.',
      'Nächster Halt. Bitte rechtzeitig aussteigen.',
    ),
  ),
  italian(
    GameSound.hornItalian,
    country: 'it',
    startKmh: 30,
    unlock: [UnlockWay(UnlockKind.stars, 60)],
    announcement: Announcement(
      'it-IT',
      'Attenzione, il treno è in partenza. Allontanarsi dalla linea gialla.',
      'Prossima fermata. Prepararsi a scendere.',
    ),
  ),
  korea(
    GameSound.hornKorea,
    country: 'kr',
    startKmh: 40,
    unlock: [UnlockWay(UnlockKind.stars, 80)],
    announcement: Announcement('ko-KR', '곧 열차가 출발합니다. 안전선 밖으로 물러서 주십시오.', '이번 역은 곧 도착합니다.'),
  ),
  spain(
    GameSound.hornSpain,
    country: 'es',
    startKmh: 40,
    unlock: [UnlockWay(UnlockKind.games, 200)],
    announcement: Announcement(
      'es-ES',
      'Atención, el tren va a efectuar su salida.',
      'Próxima parada. Prepárense para bajar.',
    ),
  ),
  french(
    GameSound.hornFrench,
    country: 'fr',
    startKmh: 30,
    unlock: [UnlockWay(UnlockKind.topKmh, 250)],
    announcement: Announcement(
      'fr-FR',
      'Mesdames et messieurs, le train va partir. Attention à la fermeture des portes.',
      'Prochain arrêt. Veuillez vous préparer à descendre.',
    ),
  ),
  bullet(
    GameSound.hornBullet,
    country: 'jp',
    startKmh: 40,
    unlock: [UnlockWay(UnlockKind.topKmh, 300)],
    announcement: Announcement('ja-JP', 'まもなく発車いたします。ドアが閉まります。ご注意ください。', 'まもなく、次の駅に到着します。'),
  ),
  china(
    GameSound.hornChina,
    country: 'cn',
    startKmh: 50,
    unlock: [UnlockWay(UnlockKind.topKmh, 350)],
    announcement: Announcement('zh-CN', '列车即将出发，请注意安全。', '前方到站，请准备下车。'),
  ),
  maglev(
    GameSound.hornMaglev,
    country: 'jp',
    startKmh: 60,
    unlock: [UnlockWay(UnlockKind.topKmh, 400)],
    announcement: Announcement('ja-JP', 'リニア列車、まもなく発車いたします。', 'まもなく、次の駅に到着します。'),
  ),
  // Junction (Nick 10.12.): one for each chapter cleared, only from there
  shunter(GameSound.hornDiesel, unlock: [UnlockWay(UnlockKind.junction, 1)]),
  hauler(GameSound.hornUsa, unlock: [UnlockWay(UnlockKind.junction, 2)]),
  comet(GameSound.hornStreamliner, unlock: [UnlockWay(UnlockKind.junction, 3)]),
  gold(GameSound.hornGold, unlock: [UnlockWay(UnlockKind.others, 18), UnlockWay(UnlockKind.week, 1)]);

  const Locomotive(this.horn, {this.country, this.startKmh = 0, this.unlock = const [], this.announcement});

  final GameSound horn;

  /// Country code (ISO 3166, lower case) of a national locomotive: its flag in the garage and its announcement.
  final String? country;

  /// km/h the ride starts at (0 = the normal start).
  final int startKmh;

  /// Ways to unlock it; empty = unlocked from the start.
  final List<UnlockWay> unlock;

  /// Spoken in the country's language; Soko has none (phone voices read Serbian badly, Nick 6.12.), only the chime.
  final Announcement? announcement;

  /// Our station chime plays at the start and now and then (before the announcement, or alone for Soko).
  bool get chimes => announcement != null || this == soko;

  /// Smoke comes out of its chimney or exhaust.
  bool get smokes => this == steam || this == diesel || this == streamliner || this == usa;

  /// Unlocked in Junction, not by a ride milestone (Gold does not wait for these).
  bool get fromJunction => unlock.any((w) => w.kind == UnlockKind.junction);
}
