import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/junction/domain/entities/junction_record_entity.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/app/ride/domain/entities/gift_kind.dart';

@LazySingleton(as: JunctionRepository)
class JunctionRepositoryImpl implements JunctionRepository {
  JunctionRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const String _stars = 'junction.stars';
  static const String _gifted = 'junction.gifted';
  static const String _fails = 'junction.fails';
  static const String _daily = 'junction.daily';
  static const String _games = 'junction.games';
  static const String _bonus = 'junction.bonus';
  static const List<GiftKind> _bonusGifts = [GiftKind.shield, GiftKind.magnet, GiftKind.car];

  Map<String, int> _map(String key) => {
    for (final String s in _prefs.getStringList(key) ?? const [])
      if (s.lastIndexOf(':') case final int i when i > 0) s.substring(0, i): int.tryParse(s.substring(i + 1)) ?? 0,
  };

  Future<void> _save(String key, Map<String, int> m) =>
      _prefs.setStringList(key, [for (final e in m.entries) '${e.key}:${e.value}']);

  @override
  Map<int, int> get stars => {for (final e in _map(_stars).entries) int.parse(e.key): e.value};

  @override
  int get next {
    final Map<int, int> s = stars;
    int n = 1;
    while (s.containsKey(n)) {
      n++;
    }
    return n;
  }

  @override
  int fails(int number) => _map(_fails)['$number'] ?? 0;

  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  String get today => _key(DateTime.now());

  @override
  int? dailyStars(String day) => _map(_daily)[day];

  @override
  int get dailyStreak {
    final Map<String, int> d = _map(_daily);
    DateTime day = DateTime.now();
    // today not won yet: the streak still stands from yesterday
    if (!d.containsKey(_key(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    int n = 0;
    while (d.containsKey(_key(day))) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }

  bool _cleared(Map<int, int> s, int chapter) =>
      [for (int i = 1; i <= JunctionLevels.perChapter; i++) chapter * JunctionLevels.perChapter + i]
          .every((n) => (s[n] ?? 0) > 0);

  @override
  int get chaptersCleared {
    final Map<int, int> s = stars;
    int n = 0;
    while (n < JunctionLevels.chapters && _cleared(s, n)) {
      n++;
    }
    return n;
  }

  @override
  int get games => _prefs.getInt(_games) ?? 0;

  @override
  Future<JunctionRecordEntity> record(JunctionLevel level, {required bool won, required int stars}) async {
    await _prefs.setInt(_games, games + 1);
    if (level.daily) {
      final Map<String, int> d = _map(_daily);
      final int? before = d[level.day!];
      if (!won) {
        return const JunctionRecordEntity();
      }
      d[level.day!] = stars > (before ?? 0) ? stars : before!;
      // keep a year of days, enough for any streak anyone will have
      while (d.length > 400) {
        d.remove(d.keys.first);
      }
      await _save(_daily, d);
      return JunctionRecordEntity(gifts: before == null ? level.gifts : const []);
    }
    final Map<String, int> f = _map(_fails);
    if (!won) {
      f['${level.number}'] = (f['${level.number}'] ?? 0) + 1;
      await _save(_fails, f);
      return const JunctionRecordEntity();
    }
    f.remove('${level.number}');
    await _save(_fails, f);
    final Map<String, int> s = _map(_stars);
    final int before = s['${level.number}'] ?? 0;
    final bool firstClear = before == 0;
    s['${level.number}'] = stars > before ? stars : before;
    await _save(_stars, s);
    // the gift comes once per level, also when the level was skipped before
    final List<String> gifted = _prefs.getStringList(_gifted) ?? [];
    final bool gift = !gifted.contains('${level.number}');
    if (gift) {
      await _prefs.setStringList(_gifted, [...gifted, '${level.number}']);
    }
    final Map<int, int> all = this.stars;
    final int c = level.chapter;
    final bool chapter = c < JunctionLevels.chapters && firstClear && _cleared(all, c);
    List<GiftKind> bonus = const [];
    final List<String> bonusDone = _prefs.getStringList(_bonus) ?? [];
    if (c < JunctionLevels.chapters && !bonusDone.contains('$c')) {
      final int sum = [for (int i = 1; i <= JunctionLevels.perChapter; i++) all[c * JunctionLevels.perChapter + i] ?? 0]
          .fold(0, (a, b) => a + b);
      if (sum == 3 * JunctionLevels.perChapter) {
        bonus = _bonusGifts;
        await _prefs.setStringList(_bonus, [...bonusDone, '$c']);
      }
    }
    return JunctionRecordEntity(
      gifts: gift ? level.gifts : const [],
      chapterDone: chapter ? c : null,
      bonus: bonus,
      extraOpened: firstClear && level.number == JunctionLevels.fixed.length,
    );
  }

  @override
  Future<void> skip(int number) async {
    final Map<String, int> s = _map(_stars);
    s.putIfAbsent('$number', () => 0);
    await _save(_stars, s);
    final Map<String, int> f = _map(_fails)..remove('$number');
    await _save(_fails, f);
  }
}
