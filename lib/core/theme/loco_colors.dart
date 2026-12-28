import 'package:material_ui/material_ui.dart';

/// The livery of one locomotive: two big colours, one for its ornament and one for its metal parts. None of the big
/// colours may look like the colour of a car (red, blue, yellow, green, pink, orange, white, black), or the locomotive
/// could be taken for a car with passengers (Nick, 26.12.).
@immutable
class LocoLivery {
  const LocoLivery({required this.main, required this.second, required this.accent, required this.trim, this.wheel});

  final Color main;
  final Color second;

  /// Stripes and ornaments.
  final Color accent;

  /// Brass, steel, handrails.
  final Color trim;

  /// Spoked wheels of a steam engine; the others have steel ones.
  final Color? wheel;
}

/// Colours of the garage locomotives (their liveries) and of the small flags next to their names. They are
/// read with `context.locoColors`, like the other colour roles.
@immutable
class LocoColors extends ThemeExtension<LocoColors> {
  const LocoColors({
    required this.ink,
    required this.white,
    required this.glass,
    required this.window,
    required this.windowFrame,
    required this.lamp,
    required this.frame,
    required this.frameLight,
    required this.wheel,
    required this.paleShade,
    required this.stack,
    required this.hover,
    required this.classic,
    required this.steam,
    required this.diesel,
    required this.electric,
    required this.soko,
    required this.night,
    required this.streamliner,
    required this.usa,
    required this.turkey,
    required this.swiss,
    required this.austrian,
    required this.german,
    required this.italian,
    required this.korea,
    required this.spain,
    required this.french,
    required this.bullet,
    required this.china,
    required this.maglev,
    required this.shunter,
    required this.hauler,
    required this.comet,
    required this.caravan,
    required this.plough,
    required this.petal,
    required this.aurora,
    required this.bullet64,
    required this.kyoto,
    required this.chrome,
    required this.titan,
    required this.manhattan,
    required this.pioneer,
    required this.zeppelin,
    required this.himalaya,
    required this.fjord,
    required this.gold,
    required this.flagEdge,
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
    required this.flagInSaffron,
    required this.flagInGreen,
    required this.flagInNavy,
    required this.flagNoRed,
    required this.flagNoBlue,
  });

  static const LocoColors standard = LocoColors(
    ink: Color(0xFF0F1336),
    white: Color(0xFFFFFFFF),
    glass: Color(0xFFA9E4FF),
    window: Color(0xFFFFE3A0),
    windowFrame: Color(0xFF1B2250),
    lamp: Color(0xFFFFF2B0),
    frame: Color(0xFF39426F),
    frameLight: Color(0xFFEDF1FF),
    wheel: Color(0xFFC9D1EA),
    paleShade: Color(0xFF8E9CCB),
    stack: Color(0xFF3A4270),
    hover: Color(0xFF7FE3FF),
    classic: LocoLivery(
      main: Color(0xFF85838F),
      second: Color(0xFFEAD8B2),
      accent: Color(0xFFC9973F),
      trim: Color(0xFFD7DEEF),
    ),
    steam: LocoLivery(
      main: Color(0xFF28707F),
      second: Color(0xFF1D5062),
      accent: Color(0xFFD9A441),
      trim: Color(0xFFE9C069),
      wheel: Color(0xFFA3344F),
    ),
    diesel: LocoLivery(
      main: Color(0xFF7E2142),
      second: Color(0xFFEBDCBB),
      accent: Color(0xFFC9973F),
      trim: Color(0xFFB9C3D8),
    ),
    electric: LocoLivery(
      main: Color(0xFF8D58D2),
      second: Color(0xFFCFC4F5),
      accent: Color(0xFFD8F26A),
      trim: Color(0xFFC3CCE4),
    ),
    soko: LocoLivery(
      main: Color(0xFFA09FAB),
      second: Color(0xFF4F4C5C),
      accent: Color(0xFFE23B45),
      trim: Color(0xFFE0B45A),
    ),
    night: LocoLivery(
      main: Color(0xFF46399C),
      second: Color(0xFFA79BE0),
      accent: Color(0xFFFFD98A),
      trim: Color(0xFFE0B45A),
    ),
    streamliner: LocoLivery(
      main: Color(0xFF93CBE0),
      second: Color(0xFF23466F),
      accent: Color(0xFFF1F6FC),
      trim: Color(0xFFD7DEEF),
      wheel: Color(0xFFA3344F),
    ),
    usa: LocoLivery(
      main: Color(0xFF6F6B78),
      second: Color(0xFFC2CBDD),
      accent: Color(0xFFA3344F),
      trim: Color(0xFFE0B45A),
      wheel: Color(0xFFD7DEEF),
    ),
    turkey: LocoLivery(
      main: Color(0xFF2FB8B8),
      second: Color(0xFFF3E3C3),
      accent: Color(0xFF0E6470),
      trim: Color(0xFFE9C069),
    ),
    swiss: LocoLivery(
      main: Color(0xFF66763F),
      second: Color(0xFF3F4B2C),
      accent: Color(0xFFD9BE7A),
      trim: Color(0xFFE0B45A),
      wheel: Color(0xFFA9B27C),
    ),
    austrian: LocoLivery(
      main: Color(0xFF4E7B7E),
      second: Color(0xFFD9E6E8),
      accent: Color(0xFFA7CBCB),
      trim: Color(0xFFC3CCE4),
    ),
    german: LocoLivery(
      main: Color(0xFFD2B98F),
      second: Color(0xFF86264A),
      accent: Color(0xFFC9973F),
      trim: Color(0xFFC3CCE4),
    ),
    italian: LocoLivery(
      main: Color(0xFF7B4A35),
      second: Color(0xFFD9BC92),
      accent: Color(0xFFF0DDB8),
      trim: Color(0xFFE0B45A),
    ),
    korea: LocoLivery(
      main: Color(0xFFA5CDBA),
      second: Color(0xFF2F5E5C),
      accent: Color(0xFF5C9688),
      trim: Color(0xFFD7DEEF),
    ),
    spain: LocoLivery(
      main: Color(0xFF74307F),
      second: Color(0xFFDDC9E6),
      accent: Color(0xFFE0A95A),
      trim: Color(0xFFD7DEEF),
    ),
    french: LocoLivery(
      main: Color(0xFFABA8BC),
      second: Color(0xFF4F4C60),
      accent: Color(0xFF9A2B52),
      trim: Color(0xFFD7DEEF),
    ),
    bullet: LocoLivery(
      main: Color(0xFFBFB39C),
      second: Color(0xFF1D6E78),
      accent: Color(0xFFF2A98C),
      trim: Color(0xFFC3CCE4),
    ),
    china: LocoLivery(
      main: Color(0xFF1A6F70),
      second: Color(0xFFD9A441),
      accent: Color(0xFFF6DC94),
      trim: Color(0xFFE9C069),
    ),
    maglev: LocoLivery(
      main: Color(0xFFC6B5F2),
      second: Color(0xFF6A54B8),
      accent: Color(0xFF6FF0FF),
      trim: Color(0xFFEDE7FF),
    ),
    shunter: LocoLivery(
      main: Color(0xFF5E9EA6),
      second: Color(0xFF2E5564),
      accent: Color(0xFFE9995A),
      trim: Color(0xFFE0B45A),
      wheel: Color(0xFFD7DEEF),
    ),
    hauler: LocoLivery(
      main: Color(0xFFA08E70),
      second: Color(0xFF4C4858),
      accent: Color(0xFFE9C069),
      trim: Color(0xFFD7DEEF),
    ),
    comet: LocoLivery(
      main: Color(0xFF6A3BC4),
      second: Color(0xFF18A9B8),
      accent: Color(0xFFFFE9A3),
      trim: Color(0xFFE0B45A),
    ),
    caravan: LocoLivery(
      main: Color(0xFFB98A55),
      second: Color(0xFF5C3B34),
      accent: Color(0xFF2F8C8A),
      trim: Color(0xFFE9C069),
      wheel: Color(0xFFD9A441),
    ),
    plough: LocoLivery(
      main: Color(0xFF5B7A99),
      second: Color(0xFF2C3E57),
      accent: Color(0xFFF0A14A),
      trim: Color(0xFFD5E1EE),
    ),
    petal: LocoLivery(
      main: Color(0xFFEBD9DF),
      second: Color(0xFF8C4A6E),
      accent: Color(0xFFF7B4CC),
      trim: Color(0xFFE9C069),
    ),
    aurora: LocoLivery(
      main: Color(0xFF23315F),
      second: Color(0xFF4FD8B8),
      accent: Color(0xFFA68CF2),
      trim: Color(0xFFC9FFE9),
    ),
    bullet64: LocoLivery(
      main: Color(0xFFB9B0C9),
      second: Color(0xFF4B3F73),
      accent: Color(0xFFF0D9A8),
      trim: Color(0xFFD7DEEF),
    ),
    kyoto: LocoLivery(
      main: Color(0xFF5B2348),
      second: Color(0xFF3A1730),
      accent: Color(0xFFD9A441),
      trim: Color(0xFFE9C069),
    ),
    chrome: LocoLivery(
      main: Color(0xFF9BA1A8),
      second: Color(0xFF6E747C),
      accent: Color(0xFFB8694C),
      trim: Color(0xFFD7DEEF),
    ),
    titan: LocoLivery(
      main: Color(0xFF56627E),
      second: Color(0xFF2F3950),
      accent: Color(0xFFD0935A),
      trim: Color(0xFFDCE5E8),
      wheel: Color(0xFFB9C4C8),
    ),
    manhattan: LocoLivery(
      main: Color(0xFFB37C66),
      second: Color(0xFF40343F),
      accent: Color(0xFFF3DDB4),
      trim: Color(0xFFE9C069),
      wheel: Color(0xFFF3DDB4),
    ),
    pioneer: LocoLivery(
      main: Color(0xFF9A6A46),
      second: Color(0xFF2F5E5C),
      accent: Color(0xFFE6D8BC),
      trim: Color(0xFFD9A441),
      wheel: Color(0xFFC08A45),
    ),
    zeppelin: LocoLivery(
      main: Color(0xFF9FA792),
      second: Color(0xFF5E6656),
      accent: Color(0xFF7E2142),
      trim: Color(0xFFE0B45A),
    ),
    himalaya: LocoLivery(
      main: Color(0xFF93597C),
      second: Color(0xFF432A45),
      accent: Color(0xFFE79A2E),
      trim: Color(0xFFE9C069),
      wheel: Color(0xFFE9C069),
    ),
    fjord: LocoLivery(
      main: Color(0xFF55625F),
      second: Color(0xFF2B3136),
      accent: Color(0xFFA3344F),
      trim: Color(0xFFE9C069),
      wheel: Color(0xFFA3344F),
    ),
    gold: LocoLivery(
      main: Color(0xFFBF9036),
      second: Color(0xFFA06F1E),
      accent: Color(0xFF7B1F3D),
      trim: Color(0xFFF5DC92),
      wheel: Color(0xFF7B1F3D),
    ),
    flagEdge: Color(0x59000000),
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
    flagInSaffron: Color(0xFFFF9933),
    flagInGreen: Color(0xFF138808),
    flagInNavy: Color(0xFF000080),
    flagNoRed: Color(0xFFBA0C2F),
    flagNoBlue: Color(0xFF00205B),
  );

  /// The outline of every train.
  final Color ink;
  final Color white;
  final Color glass;
  final Color window;
  final Color windowFrame;
  final Color lamp;

  /// Steam engines: the frame and the chimney, and the coupling rod.
  final Color frame;
  final Color frameLight;

  /// Wheels.
  final Color wheel;

  /// What a pale livery is shaded with (a dark one is shaded with [ink]).
  final Color paleShade;
  final Color stack;

  /// The light under the maglev.
  final Color hover;

  /// One livery per locomotive.
  final LocoLivery classic;
  final LocoLivery steam;
  final LocoLivery diesel;
  final LocoLivery electric;
  final LocoLivery soko;
  final LocoLivery night;
  final LocoLivery streamliner;
  final LocoLivery usa;
  final LocoLivery turkey;
  final LocoLivery swiss;
  final LocoLivery austrian;
  final LocoLivery german;
  final LocoLivery italian;
  final LocoLivery korea;
  final LocoLivery spain;
  final LocoLivery french;
  final LocoLivery bullet;
  final LocoLivery china;
  final LocoLivery maglev;
  final LocoLivery shunter;
  final LocoLivery hauler;
  final LocoLivery comet;
  final LocoLivery caravan;
  final LocoLivery plough;
  final LocoLivery petal;
  final LocoLivery aurora;
  final LocoLivery bullet64;
  final LocoLivery kyoto;
  final LocoLivery chrome;
  final LocoLivery titan;
  final LocoLivery manhattan;
  final LocoLivery pioneer;
  final LocoLivery zeppelin;
  final LocoLivery himalaya;
  final LocoLivery fjord;
  final LocoLivery gold;

  /// Flags.
  final Color flagEdge;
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
  final Color flagInSaffron;
  final Color flagInGreen;
  final Color flagInNavy;
  final Color flagNoRed;
  final Color flagNoBlue;

  @override
  LocoColors copyWith() => this;

  @override
  LocoColors lerp(ThemeExtension<LocoColors>? other, double t) => this;
}
