/// Google's in-app rating window.
abstract interface class ReviewRepository {
  /// Shows the rating window, at most once in 30 days (Google may still decide not to show it).
  Future<void> askForReview();
}
