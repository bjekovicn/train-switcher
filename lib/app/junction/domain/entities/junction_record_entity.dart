import '/app/ride/domain/entities/gift_kind.dart';

/// What a finished Junction level gave.
class JunctionRecordEntity {
  const JunctionRecordEntity({
    this.gifts = const [],
    this.chapterDone,
    this.bonus = const [],
    this.extraOpened = false,
  });

  /// Stash items for the first clear of the level (or of today's daily level); empty on a replay.
  final List<GiftKind> gifts;

  /// The chapter (0–2) whose last level this clear finished, for its locomotive.
  final int? chapterDone;

  /// Three bonus stash items when a chapter got all 30 stars for the first time.
  final List<GiftKind> bonus;

  /// Level 30 was cleared for the first time: the extra lines are open.
  final bool extraOpened;
}
