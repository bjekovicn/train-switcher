/// The phone's share sheet and Google's in-app rating window.
abstract interface class SharingRepository {
  /// Opens the share sheet with [text].
  Future<void> share(String text);

  /// Shows the rating window, at most once in 30 days (Google may still decide not to show it).
  Future<void> askForReview();
}
