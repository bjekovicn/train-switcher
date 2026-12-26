import 'package:material_ui/material_ui.dart';

/// The livery of one locomotive. Everything but [main] is optional: the painter then works it out from [main].
@immutable
class LocoLivery {
  const LocoLivery({
    required this.main,
    this.line,
    this.roof,
    this.skirt,
    this.nose,
    this.trim,
    this.frame,
    this.pilot,
    this.star,
    this.wheel,
  });

  final Color main;

  /// The stripe along the body, the roof and the lower edge.
  final Color? line;
  final Color? roof;
  final Color? skirt;

  /// The nose of a fast train, the front of a steam engine's boiler.
  final Color? nose;

  /// Steam engines: brass parts, frame, cowcatcher.
  final Color? trim;
  final Color? frame;
  final Color? pilot;
  final Color? star;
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
    classic: LocoLivery(main: Color(0xFF8E9BC2), line: Color(0xFFFFD24A)),
    steam: LocoLivery(main: Color(0xFFE2473F), trim: Color(0xFFFFC94A)),
    diesel: LocoLivery(main: Color(0xFFFF8E2B), skirt: Color(0xFF4A5276)),
    electric: LocoLivery(main: Color(0xFF3E8BFF), line: Color(0xFFFFFFFF)),
    soko: LocoLivery(main: Color(0xFFF4F7FF), nose: Color(0xFFE23B45), line: Color(0xFF2C5FC9)),
    night: LocoLivery(
      main: Color(0xFF2A3A8C),
      line: Color(0xFFE9BC4E),
      roof: Color(0xFF6F7FC8),
      star: Color(0xFFFFD96A),
    ),
    streamliner: LocoLivery(
      main: Color(0xFF2F7DE0),
      trim: Color(0xFFFFFFFF),
      roof: Color(0xFF1D4C9C),
      pilot: Color(0xFFE23B45),
      wheel: Color(0xFFE23B45),
    ),
    usa: LocoLivery(
      main: Color(0xFF4B5478),
      trim: Color(0xFFD9DFF2),
      nose: Color(0xFFAEB8D8),
      roof: Color(0xFFE23B45),
      pilot: Color(0xFFE23B45),
    ),
    turkey: LocoLivery(main: Color(0xFFF4F7FF), line: Color(0xFF1FA8A0), skirt: Color(0xFFD8353F)),
    swiss: LocoLivery(main: Color(0xFFEE3338), line: Color(0xFFFFFFFF)),
    austrian: LocoLivery(main: Color(0xFFA8283A), roof: Color(0xFF5D6686), skirt: Color(0xFF4A5276)),
    german: LocoLivery(main: Color(0xFFF4F7FF), line: Color(0xFFE2333C)),
    italian: LocoLivery(main: Color(0xFFDE2B3A), nose: Color(0xFF3B4266), line: Color(0xFFD9DFF2)),
    korea: LocoLivery(main: Color(0xFFF4F7FF), skirt: Color(0xFF24479E), line: Color(0xFF5BB8E8)),
    spain: LocoLivery(main: Color(0xFFF4F7FF), line: Color(0xFF8E2F7A)),
    french: LocoLivery(main: Color(0xFF2E55B8), roof: Color(0xFFC9D2EA), line: Color(0xFFD9DFF2)),
    bullet: LocoLivery(main: Color(0xFFF4F7FF), line: Color(0xFF2C6FE0)),
    china: LocoLivery(
      main: Color(0xFFF4F7FF),
      nose: Color(0xFFF4F7FF),
      line: Color(0xFFE2333C),
      skirt: Color(0xFFE9BC4E),
    ),
    maglev: LocoLivery(main: Color(0xFFF4F7FF), line: Color(0xFF38C6F0), skirt: Color(0xFF2A56C8)),
    shunter: LocoLivery(main: Color(0xFF3DBE74), skirt: Color(0xFFFFD24A)),
    hauler: LocoLivery(
      main: Color(0xFFC9542E),
      roof: Color(0xFF5D6686),
      line: Color(0xFFFFD24A),
      skirt: Color(0xFF4A5276),
    ),
    comet: LocoLivery(main: Color(0xFFFFC93C), nose: Color(0xFFFF8E2B), line: Color(0xFFFFFFFF)),
    gold: LocoLivery(
      main: Color(0xFFFFCB3D),
      trim: Color(0xFFFFF3C0),
      frame: Color(0xFFA8741C),
      roof: Color(0xFFE39A1E),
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

  @override
  LocoColors copyWith() => this;

  @override
  LocoColors lerp(ThemeExtension<LocoColors>? other, double t) => this;
}
