/// The phone's share sheet.
abstract interface class SharingRepository {
  /// Opens the share sheet with [text].
  Future<void> share(String text);
}
