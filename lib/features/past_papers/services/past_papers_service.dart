import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/widgets/campus_widgets.dart';
import '../models/past_paper.dart';

const maxPdfBytes = 10 * 1024 * 1024;

bool isPdf(Uint8List bytes) =>
    bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

class PastPapersService {
  const PastPapersService(this.client);
  final SupabaseClient client;
  StorageFileApi get _files => client.storage.from('past-paper-pdfs');

  Future<List<PastPaper>> browse(
    String search,
    int? semester,
    String? exam,
  ) async {
    final rows = await client.rpc(
      'browse_past_papers',
      params: {
        'p_search': search.trim(),
        'p_semester': semester,
        'p_exam_type': exam,
      },
    );
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(PastPaper.fromJson)
        .toList();
  }

  Future<List<PastPaper>> unfinished() async {
    final owner = client.auth.currentUser?.id;
    if (owner == null) return [];
    final rows = await client
        .from('past_papers')
        .select()
        .eq('user_id', owner)
        .eq('is_published', false)
        .order('created_at', ascending: false);
    return rows.map(PastPaper.fromJson).toList();
  }

  Future<void> upload({
    required String id,
    required String subject,
    required String code,
    required int semester,
    required String teacher,
    required String exam,
    required int year,
    required String description,
    required Uint8List bytes,
  }) async {
    if (bytes.length > maxPdfBytes || !isPdf(bytes)) {
      throw const CampusFailure('Choose a valid PDF under 10 MB.');
    }
    final owner = client.auth.currentUser!.id;
    final path = '$owner/$id.pdf';
    final draft = await client
        .from('past_papers')
        .select('is_published')
        .eq('id', id)
        .maybeSingle();
    if (draft?['is_published'] == true) return;
    if (draft == null) {
      await client.from('past_papers').insert({
        'id': id,
        'subject_name': subject,
        'subject_code': code,
        'semester': semester,
        'teacher_name': teacher,
        'exam_type': exam,
        'year': year,
        'description': description,
        'storage_path': path,
      });
    }
    try {
      await _files.uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'application/pdf'),
      );
    } on StorageException catch (error) {
      if (error.statusCode != '409' && error.error != 'Duplicate') rethrow;
    }
    await client
        .from('past_papers')
        .update({'is_published': true})
        .eq('id', id)
        .select('id')
        .single();
  }

  Future<Uint8List> download(PastPaper paper) async {
    final bytes = await _files.download(paper.path);
    if (!isPdf(bytes)) {
      throw const CampusFailure('The stored file is not a valid PDF.');
    }
    return bytes;
  }

  Future<void> delete(PastPaper paper) async {
    await client
        .from('past_papers')
        .update({'is_published': false})
        .eq('id', paper.id)
        .select('id')
        .single();
    try {
      await _files.remove([paper.path]);
    } on StorageException catch (error) {
      if (error.statusCode != '404') rethrow;
    }
    await client.from('past_papers').delete().eq('id', paper.id);
  }
}
