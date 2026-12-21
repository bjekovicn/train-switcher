/// A station announcement in the country's language, spoken by the phone's own voice.
class AnnouncementEntity {
  const AnnouncementEntity(this.language, this.departing, this.nextStation);

  /// BCP 47 tag, for example `fr-FR`.
  final String language;
  final String departing;
  final String nextStation;
}
