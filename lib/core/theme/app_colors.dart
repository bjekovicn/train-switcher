import 'package:material_ui/material_ui.dart';

import '/core/theme/app_palette.dart';

/// Colour roles. Widgets and painters read them with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.panel,
    required this.button,
    required this.line,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.danger,
    required this.lifeOff,
    required this.overlay,
    required this.rail,
    required this.railOff,
    required this.sleeper,
    required this.tunnel,
    required this.ink,
    required this.hillFar,
    required this.hillNear,
    required this.ballast,
    required this.skin,
    required this.darkness,
    required this.sun,
    required this.water,
    required this.rock,
    required this.moon,
    required this.star,
    required this.shield,
    required this.shieldLight,
    required this.slowMotion,
    required this.magnet,
    required this.hourglass,
    required this.tree,
    required this.trunk,
    required this.loco,
    required this.coupler,
    required this.outline,
    required this.darkRoof,
    required this.windowLight,
    required this.glass,
    required this.headlight,
    required this.leverRod,
    required this.leverBase,
    required this.shade,
    required this.light,
    required this.trainRed,
    required this.trainBlue,
    required this.trainYellow,
    required this.trainGreen,
    required this.trainPink,
    required this.trainOrange,
    required this.trainWhite,
    required this.trainBlack,
    required this.playGradient,
    required this.junctionGradient,
    required this.reward,
    required this.plate,
    required this.rim,
    required this.flap,
    required this.onFlap,
    required this.ticketEdge,
    required this.medals,
  });

  static const AppColors dark = AppColors(
    background: AppPalette.night,
    panel: AppPalette.nightPanel,
    button: AppPalette.nightButton,
    line: AppPalette.nightLine,
    text: AppPalette.cream,
    textMuted: AppPalette.mist,
    accent: AppPalette.yellow,
    onAccent: AppPalette.ink,
    success: AppPalette.green,
    danger: AppPalette.red,
    lifeOff: AppPalette.slate,
    overlay: AppPalette.nightDim,
    rail: AppPalette.railWhite,
    railOff: AppPalette.railGrey,
    sleeper: AppPalette.wood,
    tunnel: AppPalette.nightDeep,
    ink: AppPalette.ink,
    hillFar: AppPalette.hillFar,
    hillNear: AppPalette.hillNear,
    ballast: AppPalette.gravel,
    skin: AppPalette.skinTone,
    darkness: AppPalette.blackout,
    sun: AppPalette.sunYellow,
    water: AppPalette.riverBlue,
    rock: AppPalette.pebble,
    moon: AppPalette.moonWhite,
    star: AppPalette.starWhite,
    shield: AppPalette.shieldBlue,
    shieldLight: AppPalette.shieldPale,
    slowMotion: AppPalette.slowLavender,
    magnet: AppPalette.red,
    hourglass: AppPalette.slowLavender,
    tree: AppPalette.pine,
    trunk: AppPalette.bark,
    loco: AppPalette.steel,
    coupler: AppPalette.coupler,
    outline: AppPalette.outlineGrey,
    darkRoof: AppPalette.darkRoof,
    windowLight: AppPalette.windowLight,
    glass: AppPalette.glass,
    headlight: AppPalette.headlight,
    leverRod: AppPalette.silver,
    leverBase: AppPalette.mist,
    shade: AppPalette.black,
    light: AppPalette.white,
    trainRed: AppPalette.carRed,
    trainBlue: AppPalette.carBlue,
    trainYellow: AppPalette.carYellow,
    trainGreen: AppPalette.carGreen,
    trainPink: AppPalette.carPink,
    trainOrange: AppPalette.carOrange,
    trainWhite: AppPalette.carWhite,
    trainBlack: AppPalette.carBlack,
    playGradient: [AppPalette.goldLight, AppPalette.goldDeep],
    junctionGradient: [AppPalette.blueLight, AppPalette.blueDeep],
    reward: AppPalette.green,
    plate: AppPalette.night,
    rim: AppPalette.white,
    flap: [AppPalette.flapTop, AppPalette.flapFold, AppPalette.flapBottom],
    onFlap: AppPalette.white,
    ticketEdge: AppPalette.paperEdge,
    medals: [
      [AppPalette.goldLight, AppPalette.goldDeep],
      [AppPalette.silverLight, AppPalette.silverDeep],
      [AppPalette.bronzeLight, AppPalette.bronzeDeep],
    ],
  );

  /// The same roles printed on a paper ticket (pause, the end of a game).
  static final AppColors ticket = dark.copyWith(
    background: AppPalette.paper,
    panel: AppPalette.paperShade,
    button: AppPalette.paperEdge,
    line: AppPalette.paperEdge,
    text: AppPalette.ink,
    textMuted: AppPalette.paperText,
    accent: AppPalette.paperRed,
    success: AppPalette.greenDark,
    danger: AppPalette.paperRed,
    lifeOff: AppPalette.paperEdge,
  );

  final Color background;
  final Color panel;
  final Color button;
  final Color line;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color danger;
  final Color lifeOff;
  final Color overlay;
  final Color rail;
  final Color railOff;
  final Color sleeper;
  final Color tunnel;
  final Color ink;
  final Color hillFar;
  final Color hillNear;

  final Color ballast;

  /// People waiting on a platform.
  final Color skin;

  final Color darkness;
  final Color sun;

  /// Ride rivers and bridges.
  final Color water;

  /// Rocks at a river's spring.
  final Color rock;
  final Color moon;
  final Color star;

  // Ride gifts: shield bubble and icon, slow motion tint, magnet, hourglass frame.
  final Color shield;
  final Color shieldLight;
  final Color slowMotion;
  final Color magnet;
  final Color hourglass;
  final Color tree;
  final Color trunk;
  final Color loco;
  final Color coupler;

  final Color outline;
  final Color darkRoof;
  final Color windowLight;
  final Color glass;
  final Color headlight;
  final Color leverRod;
  final Color leverBase;

  /// Mixed into a colour to darken it (shadows, darker parts of a train or a station).
  final Color shade;

  /// Mixed into a colour to lighten it (roofs, flashes).
  final Color light;
  final Color trainRed;
  final Color trainBlue;
  final Color trainYellow;
  final Color trainGreen;
  final Color trainPink;
  final Color trainOrange;
  final Color trainWhite;
  final Color trainBlack;

  /// The Play button on the home screen.
  final List<Color> playGradient;

  /// The Junction button under it.
  final List<Color> junctionGradient;

  /// A button that plays a rewarded ad, on every background.
  final Color reward;

  /// Railway signs (buttons, the HUD): the enamel, the white rim round it; the outline is [ink].
  final Color plate;
  final Color rim;

  /// Split-flap counters: the upper half of a card, the fold and the lower half, and the digits.
  final List<Color> flap;
  final Color onFlap;

  /// The perforated edge of a ticket (pause, the end of a game).
  final Color ticketEdge;

  /// The first three places (gold, silver, bronze), each light to dark.
  final List<List<Color>> medals;

  @override
  AppColors copyWith({
    Color? background,
    Color? panel,
    Color? button,
    Color? line,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? success,
    Color? danger,
    Color? lifeOff,
  }) => AppColors(
    background: background ?? this.background,
    panel: panel ?? this.panel,
    button: button ?? this.button,
    line: line ?? this.line,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent,
    success: success ?? this.success,
    danger: danger ?? this.danger,
    lifeOff: lifeOff ?? this.lifeOff,
    overlay: overlay,
    rail: rail,
    railOff: railOff,
    sleeper: sleeper,
    tunnel: tunnel,
    ink: ink,
    hillFar: hillFar,
    hillNear: hillNear,
    ballast: ballast,
    skin: skin,
    darkness: darkness,
    sun: sun,
    water: water,
    rock: rock,
    moon: moon,
    star: star,
    shield: shield,
    shieldLight: shieldLight,
    slowMotion: slowMotion,
    magnet: magnet,
    hourglass: hourglass,
    tree: tree,
    trunk: trunk,
    loco: loco,
    coupler: coupler,
    outline: outline,
    darkRoof: darkRoof,
    windowLight: windowLight,
    glass: glass,
    headlight: headlight,
    leverRod: leverRod,
    leverBase: leverBase,
    shade: shade,
    light: light,
    trainRed: trainRed,
    trainBlue: trainBlue,
    trainYellow: trainYellow,
    trainGreen: trainGreen,
    trainPink: trainPink,
    trainOrange: trainOrange,
    trainWhite: trainWhite,
    trainBlack: trainBlack,
    playGradient: playGradient,
    junctionGradient: junctionGradient,
    reward: reward,
    plate: plate,
    rim: rim,
    flap: flap,
    onFlap: onFlap,
    ticketEdge: ticketEdge,
    medals: medals,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}
