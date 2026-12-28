import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/library_entry.dart';
import 'api_client.dart';

class SettingsRemoteSource {
  SettingsRemoteSource(this._client);

  final ApiClient _client;

  Future<UserSettingsModel> getSettings() async {
    final Response> res =
        await _client.dio.get>('/settings');
    final dynamic raw = res.data?['settings'];
    if (raw is Map<String, dynamic>) {
      return UserSettingsModel.fromJson(raw);
    }
    return const UserSettingsModel();
  }

  Future<UserSettingsModel> updateSettings(UserSettingsModel settings) async {
    final Response> res =
        await _client.dio.put>(
      '/settings',
      data: settings.toApiPayload(),
    );
    final dynamic raw = res.data?['settings'];
    if (raw is Map<String, dynamic>) {
      return UserSettingsModel.fromJson(raw);
    }
    return settings;
  }
}

final settingsRemoteSourceProvider = Provider<SettingsRemoteSource>((Ref ref) {
  return SettingsRemoteSource(ref.watch(apiClientProvider));
});
