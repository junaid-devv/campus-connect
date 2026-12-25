import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student_profile.dart';

class ProfileService {
  const ProfileService(this.client);
  final SupabaseClient client;

  Future<void> create({
    required String name,
    required String registration,
  }) async {
    await client.from('profiles').insert({
      'id': client.auth.currentUser!.id,
      'full_name': name,
      'registration_number': normalizeRegistration(registration),
    });
  }

  Future<void> saveName(String name) async {
    await client
        .from('profiles')
        .update({'full_name': name})
        .eq('id', client.auth.currentUser!.id)
        .select('id')
        .single();
  }
}
