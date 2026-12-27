import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student_feedback.dart';

class FeedbackService {
  const FeedbackService(this.client);
  final SupabaseClient client;

  Future<List<StudentFeedback>> history() async {
    final rows = await client
        .from('feedback')
        .select()
        .order('created_at', ascending: false);
    return rows.map(StudentFeedback.fromJson).toList();
  }

  Future<void> submit({
    required String category,
    required String subject,
    required String message,
  }) async {
    await client.from('feedback').insert({
      'category': category,
      'subject': subject,
      'message': message,
    });
  }
}
