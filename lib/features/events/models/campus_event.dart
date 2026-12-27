const eventCategories = [
  'Workshops',
  'Seminars',
  'Competitions',
  'Sports',
  'Society events',
  'Other',
];

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.organiser,
    required this.startsAt,
    required this.venue,
    required this.poster,
    required this.demo,
  });
  factory CampusEvent.fromJson(Map<String, dynamic> row) => CampusEvent(
    id: row['id'] as String,
    title: row['title'] as String,
    description: row['description'] as String,
    category: row['category'] as String,
    organiser: row['organiser'] as String,
    startsAt: DateTime.parse(row['starts_at'] as String),
    venue: row['venue'] as String,
    poster: row['poster_path'] as String?,
    demo: row['is_demo'] as bool,
  );
  final String id;
  final String title;
  final String description;
  final String category;
  final String organiser;
  final DateTime startsAt;
  final String venue;
  final String? poster;
  final bool demo;
}
