import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/campus_time.dart';
import '../models/lost_item.dart';

class LostFoundService {
  const LostFoundService(this.client);
  final SupabaseClient client;

  StorageFileApi get _images => client.storage.from('lost-found-images');

  Future<List<LostItem>> browse({
    required String search,
    required String? type,
    required String? category,
  }) async {
    final rows = await client.rpc(
      'browse_lost_found',
      params: {
        'p_search': search.trim(),
        'p_type': type,
        'p_category': category,
      },
    );
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(LostItem.fromJson)
        .toList();
  }

  Future<LostItem?> item(String id) async {
    final row = await client
        .from('lost_found_items')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : LostItem.fromJson(row);
  }

  Future<String?> contact(String id) async {
    final row = await client
        .from('lost_found_contacts')
        .select('contact')
        .eq('item_id', id)
        .maybeSingle();
    return row?['contact'] as String?;
  }

  Future<String> imageUrl(String path) => _images.createSignedUrl(path, 900);

  Future<String> uploadImage(
    Uint8List bytes,
    String extension,
    String contentType,
  ) async {
    final userId = client.auth.currentUser!.id;
    final path = '$userId/${const Uuid().v4()}.$extension';
    await _images.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType),
    );
    return path;
  }

  Future<void> save({
    required String id,
    required String title,
    required String description,
    required String type,
    required String category,
    required String location,
    required DateTime date,
    required String contact,
    required String? imagePath,
    required String? previousImage,
  }) async {
    await client.rpc(
      'save_lost_found_item',
      params: {
        'p_id': id,
        'p_title': title,
        'p_description': description,
        'p_type': type,
        'p_category': category,
        'p_location': location,
        'p_item_date': calendarDate(date),
        'p_image_path': imagePath,
        'p_contact': contact,
      },
    );
    if (previousImage != imagePath) await removeUnlinkedImage(previousImage);
  }

  Future<void> resolve(String id) async {
    await client
        .from('lost_found_items')
        .update({'status': 'Resolved'})
        .eq('id', id)
        .select('id')
        .single();
  }

  Future<void> delete(LostItem item) async {
    await client.from('lost_found_items').delete().eq('id', item.id);
    await removeUnlinkedImage(item.imagePath);
  }

  Future<void> removeUnlinkedImage(String? path) async {
    if (path == null) return;
    try {
      await _images.remove([path]);
    } on StorageException {
      // A linked photo is protected by Storage RLS. An unlinked photo can
      // also be cleaned up later without affecting the item.
    }
  }
}
