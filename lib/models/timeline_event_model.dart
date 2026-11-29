class TimelineEventModel {
  final String id;
  final String title;
  final String periodDescription;
  final int approximateYear; // Negative for BCE, positive for CE for numerical chronological comparison
  final String historicalFigure;
  final String locationName;
  final String fact;

  const TimelineEventModel({
    required this.id,
    required this.title,
    required this.periodDescription,
    required this.approximateYear,
    required this.historicalFigure,
    required this.locationName,
    required this.fact,
  });
}
