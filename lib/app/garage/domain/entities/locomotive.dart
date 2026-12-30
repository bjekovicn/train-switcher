import '/app/audio/domain/entities/audio_sound.dart';
import '/app/garage/domain/entities/announcement_entity.dart';
import '/app/garage/domain/entities/unlock_kind.dart';
import '/app/garage/domain/entities/unlock_way_entity.dart';

/// The locomotives of the garage (Faza C, Nick 6.12.). They change only the look, the horn, the announcement and
/// the start speed, never the rules or the points. A start speed is the same as a few taps on the speedometer, which
/// every player can do, so the leaderboard stays fair; the tutorial always starts at the normal speed.
/// Names are generic: no real train, brand or company names and no logos (Soko is the one exception, Nick 6.12.).
enum Locomotive {
  classic(AudioSound.horn),
  steam(AudioSound.hornSteam),
  diesel(AudioSound.hornDiesel, unlock: [UnlockWayEntity(UnlockKind.games, 25)]),
  electric(AudioSound.hornElectric, unlock: [UnlockWayEntity(UnlockKind.topKmh, 150)]),
  soko(AudioSound.hornSoko, country: 'rs', startKmh: 20, unlock: [UnlockWayEntity(UnlockKind.passengers, 4000)]),
  night(AudioSound.hornNight, unlock: [UnlockWayEntity(UnlockKind.tunnels, 25)]),
  streamliner(
    AudioSound.hornStreamliner,
    country: 'gb',
    unlock: [UnlockWayEntity(UnlockKind.stars, 20)],
    announcement: AnnouncementEntity(
      'en-GB',
      'The train is now departing. Please stand clear of the doors.',
      'The next station is coming up. Please mind the step.',
    ),
  ),
  usa(
    AudioSound.hornUsa,
    country: 'us',
    unlock: [UnlockWayEntity(UnlockKind.passengers, 5000)],
    announcement: AnnouncementEntity(
      'en-US',
      'All aboard! The train is now departing.',
      'Next stop coming up. Please watch your step.',
    ),
  ),
  turkey(
    AudioSound.hornTurkey,
    country: 'tr',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.passengers, 10000)],
    announcement: AnnouncementEntity(
      'tr-TR',
      'Sayın yolcularımız, trenimiz hareket etmek üzeredir.',
      'Bir sonraki durak yaklaşıyor. İnmeye hazırlanın.',
    ),
  ),
  swiss(
    AudioSound.hornSwiss,
    country: 'ch',
    unlock: [UnlockWayEntity(UnlockKind.stars, 40)],
    announcement: AnnouncementEntity(
      'de-CH',
      'Bitte einsteigen. Der Zug fährt gleich ab.',
      'Nächster Halt. Bitte in Fahrtrichtung aussteigen.',
    ),
  ),
  austrian(
    AudioSound.hornAustrian,
    country: 'at',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.games, 75)],
    announcement: AnnouncementEntity(
      'de-AT',
      'Grüß Gott! Bitte einsteigen, der Zug fährt ab.',
      'Nächster Halt. Bitte rechtzeitig zum Ausstieg begeben.',
    ),
  ),
  german(
    AudioSound.hornGerman,
    country: 'de',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.games, 120)],
    announcement: AnnouncementEntity(
      'de-DE',
      'Bitte einsteigen und Türen schließen. Der Zug fährt ab.',
      'Nächster Halt. Bitte rechtzeitig aussteigen.',
    ),
  ),
  italian(
    AudioSound.hornItalian,
    country: 'it',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.stars, 60)],
    announcement: AnnouncementEntity(
      'it-IT',
      'Attenzione, il treno è in partenza. Allontanarsi dalla linea gialla.',
      'Prossima fermata. Prepararsi a scendere.',
    ),
  ),
  korea(
    AudioSound.hornKorea,
    country: 'kr',
    startKmh: 40,
    unlock: [UnlockWayEntity(UnlockKind.stars, 80)],
    announcement: AnnouncementEntity('ko-KR', '곧 열차가 출발합니다. 안전선 밖으로 물러서 주십시오.', '이번 역은 곧 도착합니다.'),
  ),
  spain(
    AudioSound.hornSpain,
    country: 'es',
    startKmh: 40,
    unlock: [UnlockWayEntity(UnlockKind.games, 200)],
    announcement: AnnouncementEntity(
      'es-ES',
      'Atención, el tren va a efectuar su salida.',
      'Próxima parada. Prepárense para bajar.',
    ),
  ),
  french(
    AudioSound.hornFrench,
    country: 'fr',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.topKmh, 250)],
    announcement: AnnouncementEntity(
      'fr-FR',
      'Mesdames et messieurs, le train va partir. Attention à la fermeture des portes.',
      'Prochain arrêt. Veuillez vous préparer à descendre.',
    ),
  ),
  bullet(
    AudioSound.hornBullet,
    country: 'jp',
    startKmh: 40,
    unlock: [UnlockWayEntity(UnlockKind.topKmh, 300)],
    announcement: AnnouncementEntity('ja-JP', 'まもなく発車いたします。ドアが閉まります。ご注意ください。', 'まもなく、次の駅に到着します。'),
  ),
  china(
    AudioSound.hornChina,
    country: 'cn',
    startKmh: 50,
    unlock: [UnlockWayEntity(UnlockKind.topKmh, 350)],
    announcement: AnnouncementEntity('zh-CN', '列车即将出发，请注意安全。', '前方到站，请准备下车。'),
  ),
  maglev(
    AudioSound.hornMaglev,
    country: 'jp',
    startKmh: 60,
    unlock: [UnlockWayEntity(UnlockKind.topKmh, 400)],
    announcement: AnnouncementEntity('ja-JP', 'リニア列車、まもなく発車いたします。', 'まもなく、次の駅に到着します。'),
  ),
  // Famous trains of the world (Nick, 26.12.)
  bullet64(
    AudioSound.hornBullet,
    country: 'jp',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.topKmh, 275)],
    announcement: AnnouncementEntity('ja-JP', 'まもなく発車いたします。ドアが閉まります。ご注意ください。', 'まもなく、次の駅に到着します。'),
  ),
  kyoto(
    AudioSound.hornNight,
    country: 'jp',
    startKmh: 20,
    unlock: [UnlockWayEntity(UnlockKind.stars, 100)],
    announcement: AnnouncementEntity('ja-JP', 'まもなく発車いたします。ドアが閉まります。ご注意ください。', 'まもなく、次の駅に到着します。'),
  ),
  chrome(
    AudioSound.hornDiesel,
    country: 'us',
    startKmh: 20,
    unlock: [UnlockWayEntity(UnlockKind.tunnels, 60)],
    announcement: AnnouncementEntity(
      'en-US',
      'All aboard! The train is now departing.',
      'Next stop coming up. Please watch your step.',
    ),
  ),
  titan(
    AudioSound.hornUsa,
    country: 'us',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.passengers, 20000)],
    announcement: AnnouncementEntity(
      'en-US',
      'All aboard! The train is now departing.',
      'Next stop coming up. Please watch your step.',
    ),
  ),
  manhattan(
    AudioSound.hornStreamliner,
    country: 'us',
    startKmh: 20,
    unlock: [UnlockWayEntity(UnlockKind.games, 160)],
    announcement: AnnouncementEntity(
      'en-US',
      'All aboard! The train is now departing.',
      'Next stop coming up. Please watch your step.',
    ),
  ),
  pioneer(
    AudioSound.hornSteam,
    country: 'gb',
    unlock: [UnlockWayEntity(UnlockKind.passengers, 2500)],
    announcement: AnnouncementEntity(
      'en-GB',
      'The train is now departing. Please stand clear of the doors.',
      'The next station is coming up. Please mind the step.',
    ),
  ),
  zeppelin(
    AudioSound.hornGerman,
    country: 'de',
    startKmh: 30,
    unlock: [UnlockWayEntity(UnlockKind.stars, 30)],
    announcement: AnnouncementEntity(
      'de-DE',
      'Bitte einsteigen und Türen schließen. Der Zug fährt ab.',
      'Nächster Halt. Bitte rechtzeitig aussteigen.',
    ),
  ),
  himalaya(
    AudioSound.hornSteam,
    country: 'in',
    unlock: [UnlockWayEntity(UnlockKind.games, 50)],
    announcement: AnnouncementEntity(
      'hi-IN',
      'कृपया ध्यान दें, ट्रेन चलने वाली है।',
      'अगला स्टेशन आने वाला है। कृपया उतरने के लिए तैयार रहें।',
    ),
  ),
  fjord(
    AudioSound.hornStreamliner,
    country: 'no',
    unlock: [UnlockWayEntity(UnlockKind.tunnels, 100)],
    announcement: AnnouncementEntity(
      'nb-NO',
      'Toget er klart til avgang. Vennligst hold avstand til dørene.',
      'Neste stasjon nærmer seg. Gjør dere klare til å gå av.',
    ),
  ),
  // Junction (Nick 10.12.): for clearing a chapter, only from there; seven of the ten chapters have one
  shunter(AudioSound.hornDiesel, unlock: [UnlockWayEntity(UnlockKind.junction, 1)]),
  caravan(AudioSound.hornSteam, unlock: [UnlockWayEntity(UnlockKind.junction, 3)]),
  hauler(AudioSound.hornUsa, unlock: [UnlockWayEntity(UnlockKind.junction, 4)]),
  plough(AudioSound.hornDiesel, unlock: [UnlockWayEntity(UnlockKind.junction, 5)]),
  comet(AudioSound.hornStreamliner, unlock: [UnlockWayEntity(UnlockKind.junction, 6)]),
  petal(AudioSound.hornNight, unlock: [UnlockWayEntity(UnlockKind.junction, 8)]),
  aurora(AudioSound.hornMaglev, unlock: [UnlockWayEntity(UnlockKind.junction, 10)]),
  gold(AudioSound.hornGold, unlock: [UnlockWayEntity(UnlockKind.others, 26), UnlockWayEntity(UnlockKind.week, 1)]);

  const Locomotive(this.horn, {this.country, this.startKmh = 0, this.unlock = const [], this.announcement});

  final AudioSound horn;

  /// Country code (ISO 3166, lower case) of a national locomotive: its flag in the garage and its announcement.
  final String? country;

  /// km/h the ride starts at (0 = the normal start).
  final int startKmh;

  /// Ways to unlock it; empty = unlocked from the start.
  final List<UnlockWayEntity> unlock;

  /// Spoken in the country's language; Soko has none (phone voices read Serbian badly, Nick 6.12.), only the chime.
  final AnnouncementEntity? announcement;

  /// Our station chime plays at the start and now and then (before the announcement, or alone for Soko).
  bool get chimes => announcement != null || this == soko;

  /// Smoke comes out of its chimney or exhaust.
  bool get smokes => const {
    steam,
    diesel,
    streamliner,
    usa,
    shunter,
    hauler,
    caravan,
    plough,
    titan,
    manhattan,
    pioneer,
    himalaya,
    fjord,
    gold,
  }.contains(this);

  /// Unlocked from the start, for every player.
  bool get isFree => unlock.isEmpty;

  /// Unlocked in Junction, not by a ride milestone (Gold does not wait for these).
  bool get fromJunction => unlock.any((w) => w.kind == UnlockKind.junction);

  /// The one for clearing Junction chapter [index] (0 is the first); some chapters have none.
  static Locomotive? ofChapter(int index) =>
      values.where((l) => l.unlock.any((w) => w.kind == UnlockKind.junction && w.goal == index + 1)).firstOrNull;
}
