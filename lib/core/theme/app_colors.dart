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
    required this.tunnelRim,
    required this.ink,
    required this.hillFar,
    required this.hillNear,
    required this.skyDay,
    required this.hillFarDay,
    required this.hillNearDay,
    required this.skyDusk,
    required this.hillFarDusk,
    required this.hillNearDusk,
    required this.skyDawn,
    required this.hillFarDawn,
    required this.hillNearDawn,
    required this.skyNight,
    required this.hillFarNight,
    required this.hillNearNight,
    required this.ballast,
    required this.ballastEdge,
    required this.rideSleeper,
    required this.railEdge,
    required this.rideRailOff,
    required this.skin,
    required this.tunnelWall,
    required this.tunnelPortal,
    required this.tunnelPortalRim,
    required this.darkness,
    required this.sun,
    required this.water,
    required this.waterLight,
    required this.rock,
    required this.bridgeDeck,
    required this.bridgeRailing,
    required this.moon,
    required this.moonCrater,
    required this.star,
    required this.shield,
    required this.shieldLight,
    required this.slowMotion,
    required this.magnet,
    required this.hourglass,
    required this.tree,
    required this.treeLight,
    required this.trunk,
    required this.loco,
    required this.coupler,
    required this.couplerSteel,
    required this.couplerPin,
    required this.outline,
    required this.darkHall,
    required this.darkRoof,
    required this.windowLight,
    required this.glass,
    required this.headlight,
    required this.headlightGlow,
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
  });

  static const AppColors dark = AppColors(
    background: AppPalette.night,
    panel: AppPalette.nightPanel,
    button: AppPalette.nightButton,
    line: AppPalette.nightLine,
    text: AppPalette.cream,
    textMuted: AppPalette.mist,
    accent: AppPalette.yellow,
    onAccent: AppPalette.night,
    success: AppPalette.green,
    danger: AppPalette.red,
    lifeOff: AppPalette.slate,
    overlay: AppPalette.nightDim,
    rail: AppPalette.railWhite,
    railOff: AppPalette.railGrey,
    sleeper: AppPalette.wood,
    tunnel: AppPalette.nightDeep,
    tunnelRim: AppPalette.rimGrey,
    ink: AppPalette.night,
    hillFar: AppPalette.hillFar,
    hillNear: AppPalette.hillNear,
    skyDay: AppPalette.dayBlue,
    hillFarDay: AppPalette.dayHillFar,
    hillNearDay: AppPalette.dayHillNear,
    skyDusk: AppPalette.duskViolet,
    hillFarDusk: AppPalette.duskHillFar,
    hillNearDusk: AppPalette.duskHillNear,
    skyDawn: AppPalette.dawnIndigo,
    hillFarDawn: AppPalette.dawnHillFar,
    hillNearDawn: AppPalette.dawnHillNear,
    skyNight: AppPalette.nightSky,
    hillFarNight: AppPalette.nightHillFar,
    hillNearNight: AppPalette.nightHillNear,
    ballast: AppPalette.gravel,
    ballastEdge: AppPalette.gravelEdge,
    rideSleeper: AppPalette.darkWood,
    railEdge: AppPalette.railShadow,
    rideRailOff: AppPalette.railDim,
    skin: AppPalette.skinTone,
    tunnelWall: AppPalette.slate,
    tunnelPortal: AppPalette.nightButton,
    tunnelPortalRim: AppPalette.stoneGrey,
    darkness: AppPalette.blackout,
    sun: AppPalette.sunYellow,
    water: AppPalette.riverBlue,
    waterLight: AppPalette.riverLight,
    rock: AppPalette.pebble,
    bridgeDeck: AppPalette.deckWood,
    bridgeRailing: AppPalette.steel,
    moon: AppPalette.moonWhite,
    moonCrater: AppPalette.moonGrey,
    star: AppPalette.starWhite,
    shield: AppPalette.shieldBlue,
    shieldLight: AppPalette.shieldPale,
    slowMotion: AppPalette.slowLavender,
    magnet: AppPalette.red,
    hourglass: AppPalette.sand,
    tree: AppPalette.pine,
    treeLight: AppPalette.pineLight,
    trunk: AppPalette.bark,
    loco: AppPalette.steel,
    coupler: AppPalette.coupler,
    couplerSteel: AppPalette.outlineGrey,
    couplerPin: AppPalette.moonGrey,
    outline: AppPalette.outlineGrey,
    darkHall: AppPalette.darkCab,
    darkRoof: AppPalette.darkRoof,
    windowLight: AppPalette.windowLight,
    glass: AppPalette.glass,
    headlight: AppPalette.headlight,
    headlightGlow: AppPalette.warmLight,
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
    playGradient: [AppPalette.yellow, AppPalette.orange],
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
  final Color tunnelRim;
  final Color ink;
  final Color hillFar;
  final Color hillNear;

  /// Ride day and night: sky and hills at day, dusk and dawn (night uses background and hills).
  final Color skyDay;
  final Color hillFarDay;
  final Color hillNearDay;
  final Color skyDusk;
  final Color hillFarDusk;
  final Color hillNearDusk;
  final Color skyDawn;
  final Color hillFarDawn;
  final Color hillNearDawn;

  /// Ride: night sky, and the track bed (gravel, dark sleepers, rails with a dark edge).
  final Color skyNight;
  final Color hillFarNight;
  final Color hillNearNight;
  final Color ballast;
  final Color ballastEdge;
  final Color rideSleeper;
  final Color railEdge;
  final Color rideRailOff;

  /// People waiting on a platform.
  final Color skin;

  /// Ride tunnels: walls, portals and the dark inside.
  final Color tunnelWall;
  final Color tunnelPortal;
  final Color tunnelPortalRim;
  final Color darkness;
  final Color sun;

  /// Ride rivers and bridges.
  final Color water;
  final Color waterLight;

  /// Rocks at a river's spring.
  final Color rock;
  final Color bridgeDeck;
  final Color bridgeRailing;
  final Color moon;
  final Color moonCrater;
  final Color star;

  // Ride gifts: shield bubble and icon, slow motion tint, magnet, hourglass frame.
  final Color shield;
  final Color shieldLight;
  final Color slowMotion;
  final Color magnet;
  final Color hourglass;
  final Color tree;
  final Color treeLight;
  final Color trunk;
  final Color loco;
  final Color coupler;

  /// Ride drawbar and buffers between cars: steel and the bright hook pin.
  final Color couplerSteel;
  final Color couplerPin;
  final Color outline;
  final Color darkHall;
  final Color darkRoof;
  final Color windowLight;
  final Color glass;
  final Color headlight;
  final Color headlightGlow;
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

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}
