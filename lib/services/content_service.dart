import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rafiq_alwird/models/content_item.dart';

class ContentService {
  final _client = Supabase.instance.client;

  Future<List<ContentItem>> fetchAllContent() async {
    final response = await _client
        .from('content_items')
        .select()
        .order('id', ascending: true);

    return (response as List)
        .map((item) => ContentItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
