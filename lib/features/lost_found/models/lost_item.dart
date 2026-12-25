const lostCategories = [
  'Student ID cards',
  'Electronics',
  'Books',
  'Accessories',
  'Other',
];
const lostItemTypes = ['Lost', 'Found'];

class LostItem {
  const LostItem({
    required this.id,
    required this.owner,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    required this.location,
    required this.date,
    required this.postedAt,
    required this.imagePath,
    required this.isResolved,
  });

  factory LostItem.fromJson(Map<String, dynamic> row) => LostItem(
    id: row['id'] as String,
    owner: row['user_id'] as String,
    title: row['title'] as String,
    description: row['description'] as String,
    type: row['item_type'] as String,
    category: row['category'] as String,
    location: row['location'] as String,
    date: DateTime.parse(row['item_date'] as String),
    postedAt: DateTime.parse(row['created_at'] as String),
    imagePath: row['image_path'] as String?,
    isResolved: row['status'] == 'Resolved',
  );

  final String id;
  final String owner;
  final String title;
  final String description;
  final String type;
  final String category;
  final String location;
  final DateTime date;
  final DateTime postedAt;
  final String? imagePath;
  final bool isResolved;
}
