import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/entities/unlock_kind.dart';
import '/app/garage/domain/entities/unlock_way_entity.dart';
import '/core/gen/l10n/app_localizations.dart';

/// The texts of a garage locomotive in the player's language.
extension LocomotiveTexts on Locomotive {
  String name(AppLocalizations l) => switch (this) {
    Locomotive.classic => l.locoClassic,
    Locomotive.steam => l.locoSteam,
    Locomotive.diesel => l.locoDiesel,
    Locomotive.electric => l.locoElectric,
    Locomotive.soko => l.locoSoko,
    Locomotive.night => l.locoNight,
    Locomotive.streamliner => l.locoStreamliner,
    Locomotive.usa => l.locoUsa,
    Locomotive.turkey => l.locoTurkey,
    Locomotive.swiss => l.locoSwiss,
    Locomotive.austrian => l.locoAustrian,
    Locomotive.german => l.locoGerman,
    Locomotive.italian => l.locoItalian,
    Locomotive.korea => l.locoKorea,
    Locomotive.spain => l.locoSpain,
    Locomotive.french => l.locoFrench,
    Locomotive.bullet => l.locoBullet,
    Locomotive.china => l.locoChina,
    Locomotive.maglev => l.locoMaglev,
    Locomotive.shunter => l.locoShunter,
    Locomotive.hauler => l.locoHauler,
    Locomotive.comet => l.locoComet,
    Locomotive.bullet64 => l.locoBullet64,
    Locomotive.kyoto => l.locoKyoto,
    Locomotive.chrome => l.locoChrome,
    Locomotive.titan => l.locoTitan,
    Locomotive.manhattan => l.locoManhattan,
    Locomotive.pioneer => l.locoPioneer,
    Locomotive.zeppelin => l.locoZeppelin,
    Locomotive.himalaya => l.locoHimalaya,
    Locomotive.fjord => l.locoFjord,
    Locomotive.gold => l.locoGold,
  };

  String hornName(AppLocalizations l) => switch (this) {
    Locomotive.classic => l.hornClassic,
    Locomotive.steam => l.hornSteam,
    Locomotive.diesel => l.hornDiesel,
    Locomotive.electric => l.hornElectric,
    Locomotive.night => l.hornSoft,
    Locomotive.soko ||
    Locomotive.austrian ||
    Locomotive.german ||
    Locomotive.french ||
    Locomotive.spain => l.hornTwoTone,
    Locomotive.streamliner => l.hornThreeChime,
    Locomotive.usa => l.hornChimeBell,
    Locomotive.swiss => l.hornAlpine,
    Locomotive.italian || Locomotive.turkey => l.hornBright,
    Locomotive.korea => l.hornClear,
    Locomotive.bullet => l.hornHighAir,
    Locomotive.china => l.hornLong,
    Locomotive.maglev => l.hornElectronic,
    Locomotive.shunter => l.hornDiesel,
    Locomotive.hauler => l.hornChimeBell,
    Locomotive.comet => l.hornThreeChime,
    Locomotive.bullet64 => l.hornHighAir,
    Locomotive.kyoto => l.hornSoft,
    Locomotive.chrome => l.hornDiesel,
    Locomotive.titan => l.hornChimeBell,
    Locomotive.manhattan || Locomotive.fjord => l.hornThreeChime,
    Locomotive.pioneer || Locomotive.himalaya => l.hornSteam,
    Locomotive.zeppelin => l.hornTwoTone,
    Locomotive.gold => l.hornFanfare,
  };

  String fact(AppLocalizations l) => switch (this) {
    Locomotive.classic => l.factClassic,
    Locomotive.steam => l.factSteam,
    Locomotive.diesel => l.factDiesel,
    Locomotive.electric => l.factElectric,
    Locomotive.soko => l.factSoko,
    Locomotive.night => l.factNight,
    Locomotive.streamliner => l.factStreamliner,
    Locomotive.usa => l.factUsa,
    Locomotive.turkey => l.factTurkey,
    Locomotive.swiss => l.factSwiss,
    Locomotive.austrian => l.factAustrian,
    Locomotive.german => l.factGerman,
    Locomotive.italian => l.factItalian,
    Locomotive.korea => l.factKorea,
    Locomotive.spain => l.factSpain,
    Locomotive.french => l.factFrench,
    Locomotive.bullet => l.factBullet,
    Locomotive.china => l.factChina,
    Locomotive.maglev => l.factMaglev,
    Locomotive.shunter => l.factShunter,
    Locomotive.hauler => l.factHauler,
    Locomotive.comet => l.factComet,
    Locomotive.bullet64 => l.factBullet64,
    Locomotive.kyoto => l.factKyoto,
    Locomotive.chrome => l.factChrome,
    Locomotive.titan => l.factTitan,
    Locomotive.manhattan => l.factManhattan,
    Locomotive.pioneer => l.factPioneer,
    Locomotive.zeppelin => l.factZeppelin,
    Locomotive.himalaya => l.factHimalaya,
    Locomotive.fjord => l.factFjord,
    Locomotive.gold => l.factGold,
  };
}

/// What a way of unlocking asks for.
extension UnlockWayTexts on UnlockWayEntity {
  String text(AppLocalizations l) => switch (kind) {
    UnlockKind.passengers => l.unlockPassengers(goal),
    UnlockKind.games => l.unlockGames(goal),
    UnlockKind.topKmh => l.unlockTopKmh(goal),
    UnlockKind.tunnels => l.unlockTunnels(goal),
    UnlockKind.stars => l.unlockStars(goal),
    UnlockKind.week => l.unlockWeek,
    UnlockKind.others => l.unlockOthers,
    UnlockKind.junction => l.unlockJunction(goal),
  };
}
