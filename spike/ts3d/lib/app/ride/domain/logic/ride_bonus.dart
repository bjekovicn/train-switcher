import 'package:ts3d_probe/app/ride/domain/entities/gift_kind.dart';

/// A gift effect the game starts with (daily reward or a rewarded ad); [times] makes it last longer.
class RideBonus {
  const RideBonus(this.kind, {this.times = 1});

  final GiftKind kind;
  final int times;
}
