/// The phone's share sheet.
abstract interface class SharingRepository {
  /// Opens the share sheet with [text] and, on its own line, the game's store link.
  Future<void> share(String text);
}
