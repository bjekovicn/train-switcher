import 'package:material_ui/material_ui.dart';

/// Colours of one world of the side view (a season, the desert or the city).
@immutable
class WorldColors {
  const WorldColors({
    required this.night,
    required this.dawn,
    required this.day,
    required this.layers,
    required this.top,
    required this.earth,
    required this.stone,
    required this.cave,
    required this.plants,
    required this.board,
  });

  /// The sky from top to horizon: before the lights, at sunrise and at full day.
  final List<Color> night;
  final List<Color> dawn;
  final List<Color> day;

  /// Far, middle and near hills.
  final List<Color> layers;

  /// The ground: its surface, the earth under it (top and bottom), the stone of the arches, the caves.
  final Color top;
  final List<Color> earth;
  final List<Color> stone;
  final Color cave;

  /// Two kinds of plants: a leaf colour and its light side.
  final List<(Color, Color)> plants;

  /// The Junction board, centre and edge.
  final List<Color> board;
}

/// Colours of a land of Junction, seen from above.
@immutable
class LandColors {
  const LandColors({required this.ground, required this.stone, required this.plants, required this.board});

  final Color ground;

  /// The arch of a tunnel.
  final Color stone;

  /// Two kinds of things that grow there: the main colour and the light one.
  final List<(Color, Color)> plants;

  /// The evening over a level's board, centre and edge.
  final List<Color> board;
}

/// Colours of the side-view scene (the ride, home) and of the Junction board, read with `context.scenePalette`.
@immutable
class SceneColors extends ThemeExtension<SceneColors> {
  const SceneColors({
    required this.ink,
    required this.white,
    required this.nightLight,
    required this.dawnLight,
    required this.darkRim,
    required this.darkGlow,
    required this.whiteGlow,
    required this.darkRoof,
    required this.darkDoor,
    required this.whiteRoof,
    required this.pale,
    required this.wall,
    required this.wallShade,
    required this.window,
    required this.windowDark,
    required this.lamp,
    required this.lampLight,
    required this.warm,
    required this.headlight,
    required this.gold,
    required this.goldGlow,
    required this.moonlight,
    required this.sun,
    required this.sunHalo,
    required this.sunRing,
    required this.slow,
    required this.shieldGlow,
    required this.shieldRim,
    required this.magnetWave,
    required this.hurt,
    required this.trackSide,
    required this.trackTop,
    required this.signPost,
    required this.signPanel,
    required this.signLine,
    required this.correct,
    required this.giftDisc,
    required this.leverBase,
    required this.leverRod,
    required this.water,
    required this.bridge,
    required this.mountain,
    required this.mountainTop,
    required this.mountainHaze,
    required this.tunnelDark,
    required this.tunnelRib,
    required this.tunnelEdge,
    required this.skin,
    required this.trunk,
    required this.palm,
    required this.post,
    required this.snow,
    required this.snowShade,
    required this.fur,
    required this.furHat,
    required this.furHatLight,
    required this.feltHat,
    required this.tweed,
    required this.straw,
    required this.linen,
    required this.leather,
    required this.tie,
    required this.hair,
    required this.hairLight,
    required this.suitcase,
    required this.backpack,
    required this.santaRed,
    required this.ice,
    required this.breath,
    required this.leaf,
    required this.houseRoofs,
    required this.smoke,
    required this.smokeNight,
    required this.boardBed,
    required this.boardBallast,
    required this.coastBoard,
    required this.worlds,
    required this.lands,
  });

  static const List<Color> _night = [Color(0xFF0C1546), Color(0xFF25377F), Color(0xFF5868B4)];
  static const List<Color> _dawn = [Color(0xFF4353AC), Color(0xFFF2917E), Color(0xFFFFD594)];

  static const SceneColors standard = SceneColors(
    ink: Color(0xFF0F1336),
    white: Color(0xFFFFFFFF),
    nightLight: Color(0xFF5464BA),
    dawnLight: Color(0xFFFFC4B2),
    darkRim: Color(0xFFC3CCF5),
    darkGlow: Color(0xFF8E9BD8),
    whiteGlow: Color(0xFFE9F0FF),
    darkRoof: Color(0xFF3A3E55),
    darkDoor: Color(0xFF4A5070),
    whiteRoof: Color(0xFFAEB9D9),
    pale: Color(0xFFA7B2D6),
    wall: Color(0xFFFFF4E2),
    wallShade: Color(0xFFE9D3B8),
    window: Color(0xFFFFD681),
    windowDark: Color(0xFF5A6CA0),
    lamp: Color(0xFFFFB45A),
    lampLight: Color(0xFFFFF0BE),
    warm: Color(0xFFFFE7A8),
    headlight: Color(0xFFFFECAA),
    gold: Color(0xFFFFC531),
    goldGlow: Color(0xFFFFBE3C),
    moonlight: Color(0xFFBFD0FF),
    sun: Color(0xFFFFE66E),
    sunHalo: Color(0x38FFF4BE),
    sunRing: Color(0x66FFF0AA),
    slow: Color(0xFF5A3CE6),
    shieldGlow: Color(0xFF78D7FF),
    shieldRim: Color(0xFFE1F8FF),
    magnetWave: Color(0xFFFF5C7A),
    hurt: Color(0xFFFF3340),
    trackSide: Color(0xFF7F89B4),
    trackTop: Color(0xFFE3E9FB),
    signPost: Color(0xFF8C97C8),
    signPanel: Color(0xFF161B45),
    signLine: Color(0xFF93A0DC),
    correct: Color(0xFF7CF08A),
    giftDisc: Color(0xFF2B3780),
    leverBase: Color(0xFF4A5590),
    leverRod: Color(0xFFDDE4FF),
    water: Color(0xFF4DB8F0),
    bridge: Color(0xFFFF7A5C),
    mountain: Color(0xFF2B2458),
    mountainTop: Color(0xFF4A3E86),
    mountainHaze: Color(0x1A9682E6),
    tunnelDark: Color(0xFF17123A),
    tunnelRib: Color(0xFF2A2358),
    tunnelEdge: Color(0xFF8A7CC8),
    skin: Color(0xFFFFE0C2),
    trunk: Color(0xFF7A5140),
    palm: Color(0xFF9A6B45),
    post: Color(0xFF3A4270),
    snow: Color(0xFFFFFFFF),
    snowShade: Color(0xFFBFD6EE),
    fur: Color(0xFFFFF6E8),
    furHat: Color(0xFF7A5140),
    furHatLight: Color(0xFFB98A62),
    feltHat: Color(0xFF5B6079),
    tweed: Color(0xFF9A8F86),
    straw: Color(0xFFF3D27A),
    linen: Color(0xFFFFF6E3),
    leather: Color(0xFF9C6238),
    tie: Color(0xFFE2455A),
    hair: Color(0xFF5A3A2C),
    hairLight: Color(0xFFC98B4B),
    suitcase: Color(0xFFA9683C),
    backpack: Color(0xFF5F7F74),
    santaRed: Color(0xFFE5293B),
    ice: Color(0xFFD3ECFF),
    breath: Color(0xFFFFFFFF),
    leaf: Color(0xFFE98A3A),
    houseRoofs: [Color(0xFFC2574A), Color(0xFFD96B4F)],
    smoke: Color(0xFF7882BE),
    smokeNight: Color(0xFF968CC8),
    boardBed: Color(0xFF0B0F30),
    boardBallast: Color(0xFF333D74),
    coastBoard: [Color(0xFF006C93), Color(0xFF0A2A5C)],
    worlds: [
      WorldColors(
        night: _night,
        dawn: _dawn,
        day: [Color(0xFF58B8F5), Color(0xFFA6E0FF), Color(0xFFEAF9F0)],
        layers: [Color(0xFFA9CFE0), Color(0xFF8CCB8A), Color(0xFF6DBB63)],
        top: Color(0xFF57B54A),
        earth: [Color(0xFF8F5D3E), Color(0xFF6B4334)],
        stone: [Color(0xFFD9CCBC), Color(0xFFB3A396)],
        cave: Color(0xFF3A2830),
        plants: [(Color(0xFF2F8A4E), Color(0xFF55AE66)), (Color(0xFF4FA94C), Color(0xFF79C666))],
        board: [Color(0xFF1F4560), Color(0xFF141F4C)],
      ),
      WorldColors(
        night: _night,
        dawn: _dawn,
        day: [Color(0xFF2FA4F2), Color(0xFF84D6FF), Color(0xFFE6FAFF)],
        layers: [Color(0xFF9CC9D8), Color(0xFF36B3D9), Color(0xFFF0D9A0)],
        top: Color(0xFFF3DDA2),
        earth: [Color(0xFFD9B37C), Color(0xFFB08860)],
        stone: [Color(0xFFF1E3C8), Color(0xFFCDB692)],
        cave: Color(0xFF4A3540),
        plants: [(Color(0xFF2F9E5B), Color(0xFF2F9E5B)), (Color(0xFFC9A878), Color(0xFFC9A878))],
        board: [Color(0xFF1C4A6E), Color(0xFF142250)],
      ),
      WorldColors(
        night: [Color(0xFF1C1450), Color(0xFF55307C), Color(0xFFA9587F)],
        dawn: [Color(0xFF6D4596), Color(0xFFFF8C66), Color(0xFFFFD88C)],
        day: [Color(0xFF4DB6EE), Color(0xFFABE0F2), Color(0xFFFFF0CC)],
        layers: [Color(0xFFEDBB95), Color(0xFFE79C66), Color(0xFFE08549)],
        top: Color(0xFFF2AE62),
        earth: [Color(0xFFCC6E3E), Color(0xFFA34E36)],
        stone: [Color(0xFFE3A066), Color(0xFFB87445)],
        cave: Color(0xFF45222E),
        plants: [(Color(0xFF3F9A68), Color(0xFF3F9A68)), (Color(0xFFB8623A), Color(0xFFB8623A))],
        board: [Color(0xFF4A3158), Color(0xFF1D1B48)],
      ),
      WorldColors(
        night: _night,
        dawn: _dawn,
        day: [Color(0xFF7FB6DE), Color(0xFFC4DCE6), Color(0xFFFBEFD6)],
        layers: [Color(0xFFB9BCD0), Color(0xFFD8A15E), Color(0xFFC9823F)],
        top: Color(0xFFCF8F3C),
        earth: [Color(0xFF855340), Color(0xFF603A33)],
        stone: [Color(0xFFCDBFB2), Color(0xFFA5958B)],
        cave: Color(0xFF38262C),
        plants: [(Color(0xFFE0762F), Color(0xFFF2A047)), (Color(0xFFC9503A), Color(0xFFE2784A))],
        board: [Color(0xFF4B2F56), Color(0xFF1C1A47)],
      ),
      WorldColors(
        night: [Color(0xFF0B1748), Color(0xFF27488C), Color(0xFF6C9CCB)],
        dawn: [Color(0xFF5868C0), Color(0xFFF3A4B4), Color(0xFFFFE6CE)],
        day: [Color(0xFF74BDF0), Color(0xFFC2E6FA), Color(0xFFF7FCFF)],
        layers: [Color(0xFFA9C6E6), Color(0xFFC5DCF2), Color(0xFFE9F4FF)],
        top: Color(0xFFFFFFFF),
        earth: [Color(0xFF7FA9D6), Color(0xFF557CB3)],
        stone: [Color(0xFFDCE8F5), Color(0xFFA9BEDB)],
        cave: Color(0xFF24355F),
        plants: [(Color(0xFF4E86A8), Color(0xFFFFFFFF)), (Color(0xFF5E97B8), Color(0xFFFFFFFF))],
        board: [Color(0xFF2A4A80), Color(0xFF152152)],
      ),
      WorldColors(
        night: [Color(0xFF0E1240), Color(0xFF2F2F78), Color(0xFF775AA6)],
        dawn: [Color(0xFF4A4AA0), Color(0xFFF08A84), Color(0xFFFFD09A)],
        day: [Color(0xFF5CAEEA), Color(0xFFAFDCF7), Color(0xFFF1F8FC)],
        layers: [Color(0xFFA3B4D6), Color(0xFF7D91C2), Color(0xFF6FA873)],
        top: Color(0xFF6DB566),
        earth: [Color(0xFF6A6F8E), Color(0xFF4A4F70)],
        stone: [Color(0xFFC9CFE2), Color(0xFF9AA3C2)],
        cave: Color(0xFF262B4A),
        plants: [(Color(0xFF4FA36A), Color(0xFF74BE80)), (Color(0xFFFFE3A0), Color(0xFFFFE3A0))],
        board: [Color(0xFF2C3680), Color(0xFF15194A)],
      ),
    ],
    lands: [
      LandColors(
        ground: Color(0xFF2F9A63),
        stone: Color(0xFFB9C79A),
        plants: [(Color(0xFF13693F), Color(0xFF2B9150)), (Color(0xFF1C8248), Color(0xFF7CCB5B))],
        board: [Color(0xFF0F4740), Color(0xFF0D2140)],
      ),
      LandColors(
        ground: Color(0xFFEBC7DA),
        stone: Color(0xFFF1DCE4),
        plants: [(Color(0xFFE0639A), Color(0xFFFFA9CB)), (Color(0xFF6FB46A), Color(0xFF9BD489))],
        board: [Color(0xFF6B2F66), Color(0xFF2C1A4E)],
      ),
      LandColors(
        ground: Color(0xFF7B5560),
        stone: Color(0xFF9C8791),
        plants: [(Color(0xFF33222F), Color(0xFF33222F)), (Color(0xFF45303F), Color(0xFFFF7B35))],
        board: [Color(0xFF4A2138), Color(0xFF1E1234)],
      ),
      LandColors(
        ground: Color(0xFF5A78BC),
        stone: Color(0xFFB79CF0),
        plants: [(Color(0xFF2F6483), Color(0xFFFFFFFF)), (Color(0xFF6FE0C8), Color(0xFFD6FFF4))],
        board: [Color(0xFF16305F), Color(0xFF0D1440)],
      ),
    ],
  );

  /// The outline of everything, and pure white.
  final Color ink;
  final Color white;

  /// The colour of the light over the land before the lights and at sunrise (full day is [white]).
  final Color nightLight;
  final Color dawnLight;

  // Black and white trains and stations: a light rim, the glow round them, roofs and doors.
  final Color darkRim;
  final Color darkGlow;
  final Color whiteGlow;
  final Color darkRoof;
  final Color darkDoor;
  final Color whiteRoof;
  final Color pale;

  final Color wall;
  final Color wallShade;
  final Color window;
  final Color windowDark;

  // Light: lamps, the ring of a right station, the headlight, the chosen track, the sky.
  final Color lamp;
  final Color lampLight;
  final Color warm;
  final Color headlight;
  final Color gold;
  final Color goldGlow;
  final Color moonlight;
  final Color sun;
  final Color sunHalo;
  final Color sunRing;

  // Gifts and mistakes.
  final Color slow;
  final Color shieldGlow;
  final Color shieldRim;
  final Color magnetWave;
  final Color hurt;

  // The track, the sign, the lever and what stands on a track.
  final Color trackSide;
  final Color trackTop;
  final Color signPost;
  final Color signPanel;
  final Color signLine;
  final Color correct;
  final Color giftDisc;
  final Color leverBase;
  final Color leverRod;
  final Color water;
  final Color bridge;

  // The mountain of a tunnel.
  final Color mountain;
  final Color mountainTop;
  final Color mountainHaze;
  final Color tunnelDark;
  final Color tunnelRib;
  final Color tunnelEdge;

  final Color skin;
  final Color trunk;
  final Color palm;
  final Color post;

  /// What falls in winter, autumn and spring.
  final Color snow;
  final Color leaf;

  /// The lower edge of the snow on a roof.
  final Color snowShade;

  /// Winter clothes of the passengers: the trim of a coat and the hats.
  final Color fur;
  final Color furHat;
  final Color furHatLight;
  final Color feltHat;
  final Color tweed;

  /// Clothes and luggage of the passengers in the other worlds.
  final Color straw;
  final Color linen;
  final Color leather;
  final Color tie;
  final Color hair;
  final Color hairLight;
  final Color suitcase;
  final Color backpack;

  /// The Santa hats of the holidays.
  final Color santaRed;

  /// The cold: icicles and the breath of the passengers.
  final Color ice;
  final Color breath;

  final List<Color> houseRoofs;
  final Color smoke;
  final Color smokeNight;

  /// The Junction board: the bed of a track, its ballast, the evening on the coast.
  final Color boardBed;
  final Color boardBallast;
  final List<Color> coastBoard;

  /// Spring, summer, desert, autumn, winter, city.
  final List<WorldColors> worlds;

  /// The lands only Junction has: jungle, cherry blossoms, volcano, northern lights.
  final List<LandColors> lands;

  @override
  SceneColors copyWith() => this;

  @override
  SceneColors lerp(ThemeExtension<SceneColors>? other, double t) => this;
}
