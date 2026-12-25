import 'package:in_app_review/in_app_review.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/review/domain/repositories/review_repository.dart';
import '/core/diagnostics/diagnostics.dart';

@LazySingleton(as: ReviewRepository)
class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._prefs);

  static const String _askedKey = 'reviewAskedAt';
  static const Duration _every = Duration(days: 30);
  final SharedPreferences _prefs;

  @override
  Future<void> askForReview() async {
    final int last = _prefs.getInt(_askedKey) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - last < _every.inMilliseconds) {
      return;
    }
    try {
      final InAppReview review = InAppReview.instance;
      if (await review.isAvailable()) {
        await _prefs.setInt(_askedKey, DateTime.now().millisecondsSinceEpoch);
        await review.requestReview();
      }
    } catch (e) {
      // the rating window is optional
      Diagnostics.log('sharing', 'review: $e');
    }
  }
}
