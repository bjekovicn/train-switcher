import 'dart:convert';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/core/diagnostics/diagnostics.dart';

/// The cached leaderboard as JSON text for shared_preferences, and back.
abstract final class LeaderboardCacheMapper {
  static String toJson(LeaderboardTopEntity top) => jsonEncode({
    'entries': [for (final LeaderboardEntryEntity e in top.entries) _entry(e)],
    'me': _entryOrNull(top.me),
  });

  /// Null when the text is missing or from an older, different format.
  static LeaderboardTopEntity? fromJson(String? text) {
    if (text == null) {
      return null;
    }
    try {
      final Map<String, Object?> m = jsonDecode(text) as Map<String, Object?>;
      return LeaderboardTopEntity(
        entries: [for (final Object? e in m['entries']! as List<Object?>) _fromMap(e! as Map<String, Object?>)],
        me: m['me'] == null ? null : _fromMap(m['me']! as Map<String, Object?>),
      );
    } catch (e, st) {
      // a broken cache is only refetched, but it should never happen
      Diagnostics.report(e, st, reason: 'caught: leaderboard cache');
      return null;
    }
  }

  static Map<String, Object?>? _entryOrNull(LeaderboardEntryEntity? e) => e == null ? null : _entry(e);

  static Map<String, Object?> _entry(LeaderboardEntryEntity e) => {
    'rank': e.rank,
    'name': e.name,
    'score': e.score,
    'kmh': e.topKmh,
    'me': e.isMe,
    'loco': e.loco?.name,
  };

  static LeaderboardEntryEntity _fromMap(Map<String, Object?> m) => LeaderboardEntryEntity(
    rank: m['rank']! as int,
    name: m['name']! as String,
    score: m['score']! as int,
    topKmh: m['kmh'] as int?,
    isMe: m['me']! as bool,
    loco: Locomotive.values.where((l) => l.name == m['loco']).firstOrNull,
  );
}
