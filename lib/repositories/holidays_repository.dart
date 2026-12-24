import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/holiday.dart';
import '../services/holidays_api.dart';

typedef HolidaysResult = ({List<Holiday> holidays, bool isFromCache});

/// Берёт праздники из сети, а без сети — последнюю сохранённую копию.
class HolidaysRepository {
  HolidaysRepository(this._api, this._preferences);

  final HolidaysApi _api;
  final SharedPreferences _preferences;

  static const _country = 'KZ';

  static String _cacheKey(int year) => 'holidays_${_country}_$year';

  Future<HolidaysResult> getHolidays(int year) async {
    try {
      final holidays = await _api.getPublicHolidays(year, _country) ?? [];
      await _preferences.setString(_cacheKey(year), jsonEncode(holidays));
      return (holidays: holidays, isFromCache: false);
    } catch (_) {
      final cached = _readCache(year);
      if (cached == null) rethrow;
      return (holidays: cached, isFromCache: true);
    }
  }

  List<Holiday>? _readCache(int year) {
    final json = _preferences.getString(_cacheKey(year));
    if (json == null) return null;
    return [
      for (final item in jsonDecode(json) as List<dynamic>)
        Holiday.fromJson(item as Map<String, dynamic>),
    ];
  }
}
