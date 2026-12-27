const feedbackCategories = ['Bug Report', 'Suggestion', 'Question', 'Other'];

class StudentFeedback {
  const StudentFeedback({
    required this.subject,
    required this.category,
    required this.message,
    required this.status,
    required this.createdAt,
  });
  factory StudentFeedback.fromJson(Map<String, dynamic> row) => StudentFeedback(
    subject: row['subject'] as String,
    category: row['category'] as String,
    message: row['message'] as String,
    status: row['status'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
  final String subject;
  final String category;
  final String message;
  final String status;
  final DateTime createdAt;
}
