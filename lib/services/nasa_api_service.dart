
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/neo_item.dart';
import '../core/constants.dart';

class NasaApiService {
  static const String _baseUrl = 'https://api.nasa.gov/neo/rest/v1';

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<List<NEOItem>> fetchFeed(DateTime startDate) async {
    final endDate = startDate.add(const Duration(days: 6));
    final uri = Uri.parse(
      '$_baseUrl/feed'
      '?start_date=${_fmtDate(startDate)}'
      '&end_date=${_fmtDate(endDate)}'
      '&api_key=$kNasaApiKey',
    );

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final neo = data['near_earth_objects'] as Map<String, dynamic>?;

    final list = <NEOItem>[];
    if (neo != null) {
      for (final entry in neo.entries) {
        final dateStr = entry.key;
        final arr = entry.value as List<dynamic>;
        for (final raw in arr) {
          final m = raw as Map<String, dynamic>;
          list.add(NEOItem.fromFeedMap(m, dateKey: dateStr));
        }
      }
    }

    list.sort((a, b) {
      final ad = a.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      final bd = b.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      return ad.compareTo(bd);
    });

    return list;
  }

  Future<NEOItem> lookupAsteroid(String id) async {
    final uri = Uri.parse('$_baseUrl/neo/$id?api_key=$kNasaApiKey');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return NEOItem.fromLookup(data);
  }

  Future<Map<String, dynamic>> browseAsteroids(int page) async {
    const int size = 20;
    final uri = Uri.parse('$_baseUrl/neo/browse?page=$page&size=$size&api_key=$kNasaApiKey');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final pageInfo = data['page'] as Map<String, dynamic>?;
    final totalPages = (pageInfo?['total_pages'] as num?)?.toInt();

    final neos = (data['near_earth_objects'] as List?) ?? [];
    final list = <NEOItem>[];
    for (final raw in neos) {
      list.add(NEOItem.fromLookup(raw as Map<String, dynamic>));
    }

    return {
      'items': list,
      'totalPages': totalPages,
    };
  }
}
