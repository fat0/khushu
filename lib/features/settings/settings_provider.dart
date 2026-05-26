import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/notification_type.dart';
import '../../core/models/user_settings.dart';
import '../../core/storage/hive_service.dart';

class SettingsNotifier extends StateNotifier<UserSettings> {
  SettingsNotifier() : super(HiveService.loadSettings());

  Future<void> setFiqh(Fiqh fiqh) async {
    state = state.copyWith(fiqh: fiqh);
    await HiveService.saveSettings(state);
    await HiveService.clearPrayerCache();
  }

  Future<void> setMethodId(int methodId) async {
    state = state.copyWith(methodId: methodId);
    await HiveService.saveSettings(state);
    await HiveService.clearPrayerCache();
  }

  Future<void> setLocation(double lat, double lng, String name) async {
    state = state.copyWith(latitude: lat, longitude: lng, locationName: name);
    await HiveService.saveSettings(state);
    await HiveService.clearPrayerCache();
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingComplete: true);
    await HiveService.saveSettings(state);
  }

  Future<void> setNotificationType(String prayerName, NotificationType type) async {
    final updated = Map<String, NotificationType>.from(state.notificationTypes);
    updated[prayerName] = type;
    state = state.copyWith(notificationTypes: updated);
    await HiveService.saveSettings(state);
  }

  Future<void> setCalendarType(CalendarType type) async {
    state = state.copyWith(calendarType: type);
    await HiveService.saveSettings(state);
  }

  Future<void> setUse12HourFormat(bool value) async {
    state = state.copyWith(use12HourFormat: value);
    await HiveService.saveSettings(state);
  }

}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, UserSettings>((ref) {
  return SettingsNotifier();
});
