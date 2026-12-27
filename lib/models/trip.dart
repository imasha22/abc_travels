/// Where a trip is compared to today.
enum TripStatus { upcoming, ongoing, past }

/// A planned trip: name, dates and the places in it.
class Trip {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> placeIds;

  const Trip({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.placeIds = const [],
  });

  /// Number of days, counting both the first and the last day.
  int get days => endDate.difference(startDate).inDays + 1;

  TripStatus status([DateTime? now]) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    if (today.isBefore(startDate)) return TripStatus.upcoming;
    if (today.isAfter(endDate)) return TripStatus.past;
    return TripStatus.ongoing;
  }

  Trip copyWith({
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? placeIds,
  }) {
    return Trip(
      id: id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      placeIds: placeIds ?? this.placeIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'start': startDate.toIso8601String(),
    'end': endDate.toIso8601String(),
    'places': placeIds,
  };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    title: json['title'] as String,
    startDate: DateTime.parse(json['start'] as String),
    endDate: DateTime.parse(json['end'] as String),
    placeIds: List<String>.from(json['places'] as List),
  );
}