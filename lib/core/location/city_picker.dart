import 'package:flutter/material.dart';
import 'location_service.dart';

/// Shows a bottom sheet to pick from multiple city results.
/// Returns null if dismissed without selection.
Future<LocationResult?> pickCity(BuildContext context, List<LocationResult> results) {
  if (results.isEmpty) return Future.value(null);
  if (results.length == 1) return Future.value(results.first);
  return showModalBottomSheet<LocationResult>(
    context: context,
    builder: (_) => _CityListSheet(results: results),
  );
}

class _CityListSheet extends StatelessWidget {
  final List<LocationResult> results;
  const _CityListSheet({required this.results});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: isDark ? Colors.white24 : Colors.black26,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        ...results.map((r) => ListTile(
          leading: const Icon(Icons.location_on_outlined, size: 20),
          title: Text(r.name),
          onTap: () => Navigator.of(context).pop(r),
        )),
        const SizedBox(height: 8),
      ],
    );
  }
}
