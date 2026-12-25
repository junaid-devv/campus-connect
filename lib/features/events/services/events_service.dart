import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/campus_event.dart';

class EventsService {
  const EventsService(this.client);
  final SupabaseClient client;

  Future<List<CampusEvent>> browse({
    bool upcoming = true,
    String search = '',
    String? category,
    int limit = 100,
  }) async {
    var query = client.from('events').select();
    if (upcoming) {
      query = query.gte('starts_at', DateTime.now().toUtc().toIso8601String());
    }
    if (search.trim().isNotEmpty) {
      query = query.ilike('title', '%${search.trim()}%');
    }
    if (category != null) query = query.eq('category', category);
    final rows = await query
        .order('starts_at', ascending: upcoming)
        .limit(limit);
    return rows.map(CampusEvent.fromJson).toList();
  }

  String? posterUrl(CampusEvent event) {
    final poster = event.poster;
    return poster == null
        ? null
        : client.storage.from('event-posters').getPublicUrl(poster);
  }
}
