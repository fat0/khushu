import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'location_service.dart';

class BundledCityService {
  static List<Map<String, dynamic>>? _cities;

  static Future<void> _load() async {
    if (_cities != null) return;
    final json = await rootBundle.loadString('assets/cities.json');
    _cities = List<Map<String, dynamic>>.from(jsonDecode(json));
  }

  static Future<List<LocationResult>> search(String query) async {
    await _load();
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return [];

    final results = <LocationResult>[];
    for (final city in _cities!) {
      final name = city['name'] as String;
      if (name.toLowerCase().contains(q)) {
        results.add(LocationResult(
          latitude: double.parse(city['lat'] as String),
          longitude: double.parse(city['lng'] as String),
          name: '$name, ${city['country']}',
        ));
        if (results.length >= 10) break;
      }
    }
    return results;
  }
}
