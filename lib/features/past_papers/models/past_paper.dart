const examTypes = ['Midterm', 'Final term', 'Quiz'];

class PastPaper {
  const PastPaper({
    required this.id,
    required this.owner,
    required this.subject,
    required this.code,
    required this.semester,
    required this.teacher,
    required this.exam,
    required this.year,
    required this.description,
    required this.path,
    required this.createdAt,
    required this.published,
  });
  factory PastPaper.fromJson(Map<String, dynamic> row) => PastPaper(
    id: row['id'] as String,
    owner: row['user_id'] as String,
    subject: row['subject_name'] as String,
    code: row['subject_code'] as String,
    semester: row['semester'] as int,
    teacher: row['teacher_name'] as String,
    exam: row['exam_type'] as String,
    year: row['year'] as int,
    description: row['description'] as String,
    path: row['storage_path'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    published: row['is_published'] as bool,
  );
  final String id;
  final String owner;
  final String subject;
  final String code;
  final int semester;
  final String teacher;
  final String exam;
  final int year;
  final String description;
  final String path;
  final DateTime createdAt;
  final bool published;
}
