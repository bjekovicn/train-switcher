import '/ui/shared/widgets/painting/side/world.dart';

/// What a passenger carries into the car.
enum Bag { suitcase, backpack, briefcase }

/// How passenger number [n] of a [world] is dressed: neighbours have numbers next to each other and never wear the
/// same. In winter every other passenger has a Santa hat when it is [festive].
class PassengerLook {
  const PassengerLook(this.world, this.n, {this.festive = false});

  final World world;
  final int n;
  final bool festive;

  /// How many different clothes the passengers of [world] have.
  static int kinds(World world) => switch (world) {
    World.spring => 1,
    World.summer || World.autumn || World.city => 3,
    World.winter => 4,
    World.desert => 5,
  };

  int get kind => n % kinds(world);

  bool get santa => festive && world == World.winter && n.isEven;

  /// A coat, a robe or a suit needs room under the head.
  bool get tall => world != World.spring && world != World.summer;

  /// How much higher the head is than without a coat.
  double get lift => tall ? 2.5 : 0;

  /// Sunglasses cover the eyes.
  bool get shades => world == World.summer && kind != 0;

  /// White robes with a white head cloth, with a cloak or without one.
  bool get gulf => world == World.desert && kind > 2;

  bool get umbrella => world == World.autumn && kind == 1;

  /// The gentleman with the top hat.
  bool get cane => world == World.city && kind == 1;

  /// About every second passenger carries something; an umbrella or a cane needs the hand.
  Bag? get bag => umbrella || cane
      ? null
      : switch ((n * 3 + n ~/ 4) % 5) {
          0 || 4 => world == World.city ? Bag.briefcase : Bag.suitcase,
          2 => Bag.backpack,
          _ => null,
        };
}
