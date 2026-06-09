import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/banner_model.dart';
import '../models/featured_section_model.dart';

class ContentRepository {
  const ContentRepository(this._client);

  final SupabaseClient _client;

  Future<List<BannerModel>> fetchBanners({bool includeHidden = false}) async {
    dynamic request = _client.from('banners').select();
    if (!includeHidden) request = request.eq('is_visible', true);
    final rows = await request.order('sort_order');
    return (rows as List)
        .map(
          (row) => BannerModel.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }

  Future<List<FeaturedSectionModel>> fetchFeaturedSections({
    bool includeHidden = false,
  }) async {
    dynamic request = _client.from('featured_sections').select();
    if (!includeHidden) request = request.eq('is_visible', true);
    final rows = await request.order('sort_order');
    return (rows as List)
        .map(
          (row) => FeaturedSectionModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  Future<void> createBanner(Map<String, dynamic> payload) async {
    await _client.from('banners').insert(payload);
  }

  Future<void> updateBanner(String id, Map<String, dynamic> payload) async {
    await _client.from('banners').update(payload).eq('id', id);
  }

  Future<void> deleteBanner(String id) async {
    await _client.from('banners').delete().eq('id', id);
  }

  Future<void> updateFeaturedSectionVisibility(
    String id,
    bool isVisible,
  ) async {
    await _client
        .from('featured_sections')
        .update({'is_visible': isVisible})
        .eq('id', id);
  }
}
