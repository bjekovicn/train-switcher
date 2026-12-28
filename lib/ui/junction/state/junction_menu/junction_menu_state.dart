import 'package:equatable/equatable.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/ride/domain/entities/gift_kind.dart';

/// The Junction menu: the levels with their stars, today's daily level, the stash and the Junction locomotives.
class JunctionMenuState extends Equatable {
  const JunctionMenuState({
    required this.next,
    required this.daily,
    this.stars = const {},
    this.dailyStars,
    this.streak = 0,
    this.stash = const {},
    this.owned = const {},
    this.banner,
  });

  final Map<int, int> stars;

  /// The first level not played yet.
  final JunctionLevel next;

  final JunctionLevel daily;

  /// Stars of today's daily level, null while it is not won.
  final int? dailyStars;
  final int streak;
  final Map<GiftKind, int> stash;
  final Set<Locomotive> owned;

  /// The banner ad unit, null when there are no banners.
  final String? banner;

  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  JunctionMenuState copyWith({
    Map<int, int>? stars,
    JunctionLevel? next,
    JunctionLevel? daily,
    int? Function()? dailyStars,
    int? streak,
    Map<GiftKind, int>? stash,
    Set<Locomotive>? owned,
    String? Function()? banner,
  }) => JunctionMenuState(
    stars: stars ?? this.stars,
    next: next ?? this.next,
    daily: daily ?? this.daily,
    dailyStars: dailyStars != null ? dailyStars() : this.dailyStars,
    streak: streak ?? this.streak,
    stash: stash ?? this.stash,
    owned: owned ?? this.owned,
    banner: banner != null ? banner() : this.banner,
  );

  @override
  List<Object?> get props => [stars, next, daily, dailyStars, streak, stash, owned, banner];
}
