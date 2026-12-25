import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/timetable_entry.dart';

class TimetableService {
  const TimetableService(this.client);
  final SupabaseClient client;

  Future<List<CampusSection>> sections({
    String? batch,
    String? programme,
  }) async {
    var query = client.from('sections').select();
    if (batch != null) query = query.eq('batch', batch);
    if (programme != null) query = query.eq('programme', programme);
    final rows = await query
        .order('batch', ascending: false)
        .order('code', ascending: true);
    return rows.map(CampusSection.fromJson).toList();
  }

  Future<CampusSection?> section(String id) async {
    final row = await client
        .from('sections')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : CampusSection.fromJson(row);
  }

  Future<List<TimetableEntry>> entries(String sectionId) async {
    final rows = await client
        .from('timetable_entries')
        .select()
        .eq('section_id', sectionId)
        .order('weekday', ascending: true)
        .order('start_time', ascending: true);
    return rows.map(TimetableEntry.fromJson).toList();
  }
}
