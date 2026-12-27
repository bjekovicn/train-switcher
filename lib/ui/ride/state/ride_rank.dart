import 'package:equatable/equatable.dart';

enum RankStatus {
  /// Not asked (no record, or the leaderboard is not set up).
  none,

  /// The score is being sent and the list loaded.
  waiting,

  /// No internet: the score goes up later.
  offline,

  /// Not signed in to the games account: the score waits on the phone until the player signs in.
  signedOut,

  /// [rank] is known; [behind] = points to the place above (null when first).
  ranked,

  /// Not in the loaded list: [behind] = points to the last place of it ([rank] = that place).
  belowList,
}

/// Where a new record stands on the all-time leaderboard.
class RideRank extends Equatable {
  const RideRank({this.status = RankStatus.none, this.rank, this.behind});

  final RankStatus status;
  final int? rank;
  final int? behind;

  @override
  List<Object?> get props => [status, rank, behind];
}
