class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.registrationNumber,
    required this.batch,
    required this.programme,
    required this.sectionId,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> row) => StudentProfile(
    name: row['full_name'] as String,
    registrationNumber: row['registration_number'] as String,
    batch: row['batch'] as String,
    programme: row['programme'] as String,
    sectionId: row['section_id'] as String?,
  );

  final String name;
  final String registrationNumber;
  final String batch;
  final String programme;
  final String? sectionId;
}

String normalizeRegistration(String raw) => raw.trim().toUpperCase();

String? validateRegistration(String? raw) {
  if (!RegExp(
    r'^(FA|SP)[0-9]{2}-[A-Z]{2,8}-[0-9]{2,6}$',
  ).hasMatch(normalizeRegistration(raw ?? ''))) {
    return 'Use the format FA24-BCS-999999.';
  }
  return null;
}
