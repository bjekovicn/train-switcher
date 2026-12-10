import 'package:material_ui/material_ui.dart';

/// Colours of the garage locomotives (their liveries) and of the small flags next to their names. They are
/// read with `context.locoColors`, like the other colour roles; the values are the test app's.
@immutable
class LocoColors extends ThemeExtension<LocoColors> {
  const LocoColors({
    required this.lamp,
    required this.lampGlow,
    required this.tailLight,
    required this.glass,
    required this.glassShine,
    required this.glassShine40,
    required this.glassShineSoft,
    required this.glassShineFaint,
    required this.pantoFrame,
    required this.pantoArm,
    required this.pantoStrip,
    required this.pantoInsulator,
    required this.silver,
    required this.silverLine,
    required this.white,
    required this.brass,
    required this.brassDark,
    required this.dome,
    required this.domeShine,
    required this.whistle,
    required this.sandDome,
    required this.chimney,
    required this.chimneyRim,
    required this.steelDark,
    required this.boilerDark,
    required this.boilerMid,
    required this.steamBlack,
    required this.spark,
    required this.sparkCore,
    required this.shine,
    required this.shineClear,
    required this.twinkle,
    required this.smokeLight,
    required this.smokeDark,
    required this.flagEdge,
    required this.wheelRed,
    required this.wheelRedHub,
    required this.smokebox,
    required this.steamCab,
    required this.steamCabRoof,
    required this.dieselOrange,
    required this.dieselWalkway,
    required this.dieselHood,
    required this.dieselGrille,
    required this.exhaust,
    required this.dieselCab,
    required this.dieselCabRoof,
    required this.warningBlack,
    required this.warningYellow,
    required this.electricBlue,
    required this.electricRoof,
    required this.electricSeam,
    required this.electricBox,
    required this.electricTrim,
    required this.sokoWhite,
    required this.sokoBlue,
    required this.sokoRed,
    required this.sokoBox,
    required this.nightBlue,
    required this.nightGold,
    required this.nightRoof,
    required this.nightRib,
    required this.nightWindow,
    required this.nightLamp,
    required this.nightLampGlow,
    required this.streamlinerBlue,
    required this.streamlinerDark,
    required this.streamlinerLight,
    required this.streamlinerWheel,
    required this.streamlinerHub,
    required this.streamlinerChimney,
    required this.streamlinerCab,
    required this.streamlinerCabRoof,
    required this.usaTyre,
    required this.usaBoiler,
    required this.usaSmokebox,
    required this.usaSmokeboxDoor,
    required this.usaPump,
    required this.cowCatcherBars,
    required this.swissRed,
    required this.swissRoof,
    required this.swissBox,
    required this.austrianGrey,
    required this.austrianRed,
    required this.austrianRoof,
    required this.austrianBox,
    required this.germanWhite,
    required this.germanRoof,
    required this.germanBox,
    required this.germanRed,
    required this.germanWindows,
    required this.italianRed,
    required this.italianSilver,
    required this.italianArrow,
    required this.italianBox,
    required this.italianNose,
    required this.frenchBlue,
    required this.frenchBox,
    required this.frenchRed,
    required this.bulletWhite,
    required this.bulletBlue,
    required this.bulletLine,
    required this.bulletFairing,
    required this.bulletEdge,
    required this.maglevWhite,
    required this.maglevBlue,
    required this.maglevGlow,
    required this.hsFairing,
    required this.hsBox,
    required this.chinaWhite,
    required this.chinaRed,
    required this.chinaGold,
    required this.chinaFairing,
    required this.turkeyRed,
    required this.turkeyTurquoise,
    required this.koreaWhite,
    required this.koreaBlue,
    required this.koreaSky,
    required this.spainWhite,
    required this.spainRed,
    required this.spainOrange,
    required this.spainFairing,
    required this.goldDark,
    required this.goldLight,
    required this.goldMid,
    required this.goldDeep,
    required this.goldEdge,
    required this.goldCab,
    required this.goldLining,
    required this.goldFan,
    required this.goldTrim,
    required this.shunterGreen,
    required this.shunterHood,
    required this.shunterCab,
    required this.haulerOrange,
    required this.haulerHood,
    required this.haulerStripe,
    required this.cometSilver,
    required this.cometBlue,
    required this.cometDark,
    required this.flagRsRed,
    required this.flagRsBlue,
    required this.flagUkBlue,
    required this.flagUkRed,
    required this.flagUsRed,
    required this.flagUsBlue,
    required this.flagTrRed,
    required this.flagChRed,
    required this.flagAtRed,
    required this.flagDeBlack,
    required this.flagDeRed,
    required this.flagDeGold,
    required this.flagItGreen,
    required this.flagItRed,
    required this.flagKrRed,
    required this.flagKrBlue,
    required this.flagKrBlack,
    required this.flagEsRed,
    required this.flagEsYellow,
    required this.flagFrBlue,
    required this.flagFrRed,
    required this.flagJpRed,
    required this.flagCnRed,
    required this.flagCnYellow,
  });

  static const LocoColors standard = LocoColors(
    lamp: Color(0xFFFFF4C8),
    lampGlow: Color(0xFFFFE9A8),
    tailLight: Color(0xFFB3261E),
    glass: Color(0xFF1E2A3C),
    glassShine: Color(0x7396C8FF),
    glassShine40: Color(0x6696C8FF),
    glassShineSoft: Color(0x5996C8FF),
    glassShineFaint: Color(0x4D96C8FF),
    pantoFrame: Color(0xFF2B3038),
    pantoArm: Color(0xFF4A505B),
    pantoStrip: Color(0xFF1B1E24),
    pantoInsulator: Color(0xFFC9B48A),
    silver: Color(0xFFC9CED6),
    silverLine: Color(0xFFD9DEE6),
    white: Color(0xFFFFFFFF),
    brass: Color(0xFFD9A93F),
    brassDark: Color(0xFF8F6A1E),
    dome: Color(0xFFC99A3A),
    domeShine: Color(0xFFE8C26A),
    whistle: Color(0xFFC9A24A),
    sandDome: Color(0xFF2E3138),
    chimney: Color(0xFF0D0E11),
    chimneyRim: Color(0xFF6A707C),
    steelDark: Color(0xFF2A2D33),
    boilerDark: Color(0xFF15171B),
    boilerMid: Color(0xFF4E5561),
    steamBlack: Color(0xFF1B1D22),
    spark: Color(0xFF7FD0FF),
    sparkCore: Color(0xFFBFE6FF),
    shine: Color(0xBFFFFFFF),
    shineClear: Color(0x00FFFFFF),
    twinkle: Color(0xFFFFFBE8),
    smokeLight: Color(0xFFEBEEF4),
    smokeDark: Color(0xFF3C3E44),
    flagEdge: Color(0x59000000),
    wheelRed: Color(0xFFC8372D),
    wheelRedHub: Color(0xFF6A1712),
    smokebox: Color(0xFF5A606B),
    steamCab: Color(0xFF7A1F1A),
    steamCabRoof: Color(0xFF5A1612),
    dieselOrange: Color(0xFFE8772E),
    dieselWalkway: Color(0xFFB85A1C),
    dieselHood: Color(0xFFD46A26),
    dieselGrille: Color(0xFF7C3A12),
    exhaust: Color(0xFF2B2F36),
    dieselCab: Color(0xFF5E6675),
    dieselCabRoof: Color(0xFF4A515E),
    warningBlack: Color(0xFF1B1B1B),
    warningYellow: Color(0xFFF5C542),
    electricBlue: Color(0xFF2F6FD6),
    electricRoof: Color(0xFFF3F6FB),
    electricSeam: Color(0xFFC3CEDD),
    electricBox: Color(0xFFD6DEEA),
    electricTrim: Color(0xFF1D4FA8),
    sokoWhite: Color(0xFFF4F6FA),
    sokoBlue: Color(0xFF1C3F94),
    sokoRed: Color(0xFFC6363C),
    sokoBox: Color(0xFFAEB8C8),
    nightBlue: Color(0xFF1E2D5A),
    nightGold: Color(0xFFD8B45A),
    nightRoof: Color(0xFF16214A),
    nightRib: Color(0xFF2A3A6E),
    nightWindow: Color(0xFF0C142E),
    nightLamp: Color(0xFFFFD27A),
    nightLampGlow: Color(0xFFFFC861),
    streamlinerBlue: Color(0xFF2D5C9E),
    streamlinerDark: Color(0xFF244C86),
    streamlinerLight: Color(0xFF5585C9),
    streamlinerWheel: Color(0xFFB02A23),
    streamlinerHub: Color(0xFF5A1410),
    streamlinerChimney: Color(0xFF0F1013),
    streamlinerCab: Color(0xFF1A1C21),
    streamlinerCabRoof: Color(0xFF2B2E35),
    usaTyre: Color(0xFFE9ECF1),
    usaBoiler: Color(0xFF4A505B),
    usaSmokebox: Color(0xFF8D96A5),
    usaSmokeboxDoor: Color(0xFFB9C0CB),
    usaPump: Color(0xFF3A3F48),
    cowCatcherBars: Color(0xFF6E1914),
    swissRed: Color(0xFFD52B1E),
    swissRoof: Color(0xFFA8AFBA),
    swissBox: Color(0xFF8E96A3),
    austrianGrey: Color(0xFF4A4F57),
    austrianRed: Color(0xFF8E1B24),
    austrianRoof: Color(0xFF3A3E45),
    austrianBox: Color(0xFF5B616B),
    germanWhite: Color(0xFFF5F6F8),
    germanRoof: Color(0xFFDADEE4),
    germanBox: Color(0xFFC3C9D2),
    germanRed: Color(0xFFEC0016),
    germanWindows: Color(0xFF2A3240),
    italianRed: Color(0xFFC8102E),
    italianSilver: Color(0xFFB9BFC9),
    italianArrow: Color(0xFFD6DAE0),
    italianBox: Color(0xFFA80D26),
    italianNose: Color(0xFF121418),
    frenchBlue: Color(0xFF233A7A),
    frenchBox: Color(0xFF2E4890),
    frenchRed: Color(0xFFD7263D),
    bulletWhite: Color(0xFFF4F6FA),
    bulletBlue: Color(0xFF1F4FB5),
    bulletLine: Color(0xFF7FA3E0),
    bulletFairing: Color(0xFFE2E6EE),
    bulletEdge: Color(0xFFC9D0DC),
    maglevWhite: Color(0xFFF1F3F7),
    maglevBlue: Color(0xFF1D5FB8),
    maglevGlow: Color(0xFF5BC0F8),
    hsFairing: Color(0xFFE1E5EC),
    hsBox: Color(0xFFCFD4DB),
    chinaWhite: Color(0xFFF6F7F9),
    chinaRed: Color(0xFFC8102E),
    chinaGold: Color(0xFFE8B730),
    chinaFairing: Color(0xFFE4E7EC),
    turkeyRed: Color(0xFFE30A17),
    turkeyTurquoise: Color(0xFF1FB5B0),
    koreaWhite: Color(0xFFF5F7FA),
    koreaBlue: Color(0xFF123C8C),
    koreaSky: Color(0xFF38B6E8),
    spainWhite: Color(0xFFF5F6F8),
    spainRed: Color(0xFF8C1D3A),
    spainOrange: Color(0xFFF08A24),
    spainFairing: Color(0xFFDDE1E7),
    goldDark: Color(0xFF9C6F1E),
    goldLight: Color(0xFFF7D774),
    goldMid: Color(0xFFE2B443),
    goldDeep: Color(0xFF8F651B),
    goldEdge: Color(0xFF6E4E12),
    goldCab: Color(0xFFB5852B),
    goldLining: Color(0xFF7A2230),
    goldFan: Color(0xFFD9AE48),
    goldTrim: Color(0xFFE8C15A),
    shunterGreen: Color(0xFF2E9E5B),
    shunterHood: Color(0xFF24804A),
    shunterCab: Color(0xFF1D5E39),
    haulerOrange: Color(0xFFE8711C),
    haulerHood: Color(0xFF3A3F47),
    haulerStripe: Color(0xFFF5C542),
    cometSilver: Color(0xFFC9D1DB),
    cometBlue: Color(0xFF2F6FD6),
    cometDark: Color(0xFF2A3440),
    flagRsRed: Color(0xFFC6363C),
    flagRsBlue: Color(0xFF0C4076),
    flagUkBlue: Color(0xFF012169),
    flagUkRed: Color(0xFFC8102E),
    flagUsRed: Color(0xFFB22234),
    flagUsBlue: Color(0xFF3C3B6E),
    flagTrRed: Color(0xFFE30A17),
    flagChRed: Color(0xFFD52B1E),
    flagAtRed: Color(0xFFC8102E),
    flagDeBlack: Color(0xFF000000),
    flagDeRed: Color(0xFFDD0000),
    flagDeGold: Color(0xFFFFCE00),
    flagItGreen: Color(0xFF009246),
    flagItRed: Color(0xFFCE2B37),
    flagKrRed: Color(0xFFCD2E3A),
    flagKrBlue: Color(0xFF0047A0),
    flagKrBlack: Color(0xFF000000),
    flagEsRed: Color(0xFFAA151B),
    flagEsYellow: Color(0xFFF1BF00),
    flagFrBlue: Color(0xFF0055A4),
    flagFrRed: Color(0xFFEF4135),
    flagJpRed: Color(0xFFBC002D),
    flagCnRed: Color(0xFFDE2910),
    flagCnYellow: Color(0xFFFFDE00),
  );

  // Shared parts: lamps, glass, pantographs, brass and steel
  final Color lamp;
  final Color lampGlow;
  final Color tailLight;
  final Color glass;
  final Color glassShine;
  final Color glassShine40;
  final Color glassShineSoft;
  final Color glassShineFaint;
  final Color pantoFrame;
  final Color pantoArm;
  final Color pantoStrip;
  final Color pantoInsulator;
  final Color silver;
  final Color silverLine;
  final Color white;
  final Color brass;
  final Color brassDark;
  final Color dome;
  final Color domeShine;
  final Color whistle;
  final Color sandDome;
  final Color chimney;
  final Color chimneyRim;
  final Color steelDark;
  final Color boilerDark;
  final Color boilerMid;
  final Color steamBlack;
  final Color spark;
  final Color sparkCore;
  final Color shine;
  final Color shineClear;
  final Color twinkle;
  final Color smokeLight;
  final Color smokeDark;
  final Color flagEdge;

  // Steam
  final Color wheelRed;
  final Color wheelRedHub;
  final Color smokebox;
  final Color steamCab;
  final Color steamCabRoof;

  // Diesel
  final Color dieselOrange;
  final Color dieselWalkway;
  final Color dieselHood;
  final Color dieselGrille;
  final Color exhaust;
  final Color dieselCab;
  final Color dieselCabRoof;
  final Color warningBlack;
  final Color warningYellow;

  // Electric
  final Color electricBlue;
  final Color electricRoof;
  final Color electricSeam;
  final Color electricBox;
  final Color electricTrim;

  // Soko
  final Color sokoWhite;
  final Color sokoBlue;
  final Color sokoRed;
  final Color sokoBox;

  // Night express
  final Color nightBlue;
  final Color nightGold;
  final Color nightRoof;
  final Color nightRib;
  final Color nightWindow;
  final Color nightLamp;
  final Color nightLampGlow;

  // Blue streamliner
  final Color streamlinerBlue;
  final Color streamlinerDark;
  final Color streamlinerLight;
  final Color streamlinerWheel;
  final Color streamlinerHub;
  final Color streamlinerChimney;
  final Color streamlinerCab;
  final Color streamlinerCabRoof;

  // American steam
  final Color usaTyre;
  final Color usaBoiler;
  final Color usaSmokebox;
  final Color usaSmokeboxDoor;
  final Color usaPump;
  final Color cowCatcherBars;

  // Alpine
  final Color swissRed;
  final Color swissRoof;
  final Color swissBox;
  final Color austrianGrey;
  final Color austrianRed;
  final Color austrianRoof;
  final Color austrianBox;

  // German and Italian
  final Color germanWhite;
  final Color germanRoof;
  final Color germanBox;
  final Color germanRed;
  final Color germanWindows;
  final Color italianRed;
  final Color italianSilver;
  final Color italianArrow;
  final Color italianBox;
  final Color italianNose;

  // French and Japanese
  final Color frenchBlue;
  final Color frenchBox;
  final Color frenchRed;
  final Color bulletWhite;
  final Color bulletBlue;
  final Color bulletLine;
  final Color bulletFairing;
  final Color bulletEdge;
  final Color maglevWhite;
  final Color maglevBlue;
  final Color maglevGlow;

  // Other high-speed trains
  final Color hsFairing;
  final Color hsBox;
  final Color chinaWhite;
  final Color chinaRed;
  final Color chinaGold;
  final Color chinaFairing;
  final Color turkeyRed;
  final Color turkeyTurquoise;
  final Color koreaWhite;
  final Color koreaBlue;
  final Color koreaSky;
  final Color spainWhite;
  final Color spainRed;
  final Color spainOrange;
  final Color spainFairing;

  // Gold
  final Color goldDark;
  final Color goldLight;
  final Color goldMid;
  final Color goldDeep;
  final Color goldEdge;
  final Color goldCab;
  final Color goldLining;
  final Color goldFan;
  final Color goldTrim;

  // Junction locomotives
  final Color shunterGreen;
  final Color shunterHood;
  final Color shunterCab;
  final Color haulerOrange;
  final Color haulerHood;
  final Color haulerStripe;
  final Color cometSilver;
  final Color cometBlue;
  final Color cometDark;

  // Flags next to the names in the garage
  final Color flagRsRed;
  final Color flagRsBlue;
  final Color flagUkBlue;
  final Color flagUkRed;
  final Color flagUsRed;
  final Color flagUsBlue;
  final Color flagTrRed;
  final Color flagChRed;
  final Color flagAtRed;
  final Color flagDeBlack;
  final Color flagDeRed;
  final Color flagDeGold;
  final Color flagItGreen;
  final Color flagItRed;
  final Color flagKrRed;
  final Color flagKrBlue;
  final Color flagKrBlack;
  final Color flagEsRed;
  final Color flagEsYellow;
  final Color flagFrBlue;
  final Color flagFrRed;
  final Color flagJpRed;
  final Color flagCnRed;
  final Color flagCnYellow;

  // The liveries never change or animate between themes.
  @override
  LocoColors copyWith() => this;

  @override
  LocoColors lerp(LocoColors? other, double t) => this;
}
