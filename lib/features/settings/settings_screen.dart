import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_info.dart';
import '../../core/location/location_service.dart';
import '../../core/location/bundled_city_service.dart';
import '../../core/location/city_picker.dart';
import '../../core/location/region_detector.dart';
import '../../core/models/user_settings.dart';
import '../../core/theme/app_colors.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('Settings', style: theme.textTheme.bodyLarge),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Fiqh
          const _SectionHeader('Fiqh (Juristic Method)'),
          const SizedBox(height: 8),
          _SettingsDropdown<Fiqh>(
            value: settings.fiqh,
            isDark: isDark,
            items: {
              Fiqh.sunni: "Sunni (Maliki, Hanafi, Hanbali, Shafi'i)",
              Fiqh.jafari: 'Shia (Ja\'fari)',
            },
            onChanged: (v) => ref.read(settingsProvider.notifier).setFiqh(v),
          ),

          const SizedBox(height: 24),

          // Calculation Method
          const _SectionHeader('Calculation Method'),
          const SizedBox(height: 8),
          _SettingsDropdown<int>(
            value: settings.apiMethod,
            isDark: isDark,
            items: _methods,
            onChanged: (v) => ref.read(settingsProvider.notifier).setMethodId(v),
          ),

          const SizedBox(height: 24),

          // Location
          const _SectionHeader('Location'),
          const SizedBox(height: 8),
          _InfoTile(
            label: 'Current',
            value: settings.locationName ?? 'Not set',
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await LocationService.getCurrentLocation();
                    if (result != null) {
                      final method = RegionDetector.detectMethod(
                          result.latitude, result.longitude);
                      ref.read(settingsProvider.notifier).setLocation(
                          result.latitude, result.longitude, result.name);
                      ref.read(settingsProvider.notifier).setMethodId(method);
                    }
                  },
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Use GPS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: AppColors.cream,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    hintText: 'Search city...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _searchCity(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(onPressed: _searchCity, icon: const Icon(Icons.search)),
            ],
          ),

          const SizedBox(height: 24),

          // Notifications
          const _SectionHeader('Notifications'),
          const SizedBox(height: 8),
          Material(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () => context.push('/settings/notifications'),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.notifications_outlined, size: 20,
                        color: isDark ? AppColors.sage : AppColors.deepGreen),
                    const SizedBox(width: 12),
                    Text('Prayer Notifications',
                        style: TextStyle(fontSize: 14,
                            color: isDark ? AppColors.sage : AppColors.deepGreen)),
                    const Spacer(),
                    Icon(Icons.chevron_right, size: 20,
                        color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Calendar
          const _SectionHeader('Calendar'),
          const SizedBox(height: 8),
          _SettingsDropdown<CalendarType>(
            value: settings.calendarType,
            isDark: isDark,
            items: {
              CalendarType.gregorian: 'Gregorian',
              CalendarType.hijri: 'Hijri (Islamic)',
            },
            onChanged: (v) => ref.read(settingsProvider.notifier).setCalendarType(v),
          ),

          const SizedBox(height: 24),

          // Time Format
          const _SectionHeader('Time Format'),
          const SizedBox(height: 8),
          Material(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Use 24-hour format',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.sage : AppColors.deepGreen,
                      ),
                    ),
                  ),
                  Switch(
                    value: !settings.use12HourFormat,
                    onChanged: (v) => ref.read(settingsProvider.notifier).setUse12HourFormat(!v),
                    activeColor: AppColors.sage,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // App Version
          const _AppVersionTile(),
        ],
      ),
    );
  }

  Future<void> _searchCity() async {
    final query = _cityController.text.trim();
    if (query.isEmpty) return;

    // Try bundled cities first (offline)
    final bundled = await BundledCityService.search(query);
    if (bundled.isNotEmpty) {
      final result = await pickCity(context, bundled);
      if (result == null) return;
      final method =
          RegionDetector.detectMethod(result.latitude, result.longitude);
      ref
          .read(settingsProvider.notifier)
          .setLocation(result.latitude, result.longitude, result.name);
      ref.read(settingsProvider.notifier).setMethodId(method);
      _cityController.clear();
      return;
    }

    // Fall back to internet geocoding API
    final result = await LocationService.searchCity(query);
    if (result != null) {
      final method =
          RegionDetector.detectMethod(result.latitude, result.longitude);
      ref
          .read(settingsProvider.notifier)
          .setLocation(result.latitude, result.longitude, result.name);
      ref.read(settingsProvider.notifier).setMethodId(method);
      _cityController.clear();
    }
  }

  static const _methods = {
    0: 'Shia Ithna-Ashari (Qum)',
    1: 'University of Islamic Sciences, Karachi',
    2: 'ISNA (North America)',
    3: 'Muslim World League',
    4: 'Umm Al-Qura (Makkah)',
    5: 'Egyptian General Authority',
    7: 'Tehran (Univ. of Geophysics)',
    8: 'Gulf Region',
    9: 'Kuwait',
    10: 'Qatar',
    11: 'Singapore (MUIS)',
    12: 'France (UOIF)',
    13: 'Turkey (Diyanet)',
    14: 'Russia',
    15: 'Moonsighting Committee',
  };
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
        color: AppColors.sage,
      ),
    );
  }
}

class _SettingsDropdown<T> extends StatelessWidget {
  final T value;
  final bool isDark;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  const _SettingsDropdown({
    required this.value,
    required this.isDark,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? AppColors.sage : AppColors.deepGreen,
          ),
          items: items.entries.map((e) => DropdownMenuItem<T>(
            value: e.key,
            child: Text(e.value),
          )).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _AppVersionTile extends StatelessWidget {
  const _AppVersionTile();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Divider(color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary),
        const SizedBox(height: 8),
        Text(
          AppInfo.displayVersion,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkSecondary : AppColors.lightSecondary)),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.sage : AppColors.deepGreen)),
        ],
      ),
    );
  }
}

