import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/job_filter.dart';
import '../domain/entities/job_status.dart';
import '../domain/repositories/job_filter_memory.dart';

/// [JobFilterMemory] in the local preferences file (`shared_preferences`,
/// stored next to the app data on Windows; never sent anywhere).
final class PreferencesJobFilterMemory implements JobFilterMemory {
  PreferencesJobFilterMemory(this._prefs);

  static const String _status = 'jobs.filter.status';
  static const String _practitioner = 'jobs.filter.practitioner';
  static const String _prosthetist = 'jobs.filter.prosthetist';
  static const String _rework = 'jobs.filter.rework';
  static const String _overdue = 'jobs.filter.overdue';
  static const String _archive = 'jobs.filter.archive';
  static const Set<String> keys = {
    _status,
    _practitioner,
    _prosthetist,
    _rework,
    _overdue,
    _archive,
  };

  final SharedPreferencesWithCache _prefs;

  static Future<PreferencesJobFilterMemory> create() async =>
      PreferencesJobFilterMemory(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: keys,
          ),
        ),
      );

  @override
  JobFilter? load() {
    if (!keys.any(_prefs.containsKey)) {
      return null;
    }
    T? byName<T extends Enum>(List<T> values, String key) {
      final name = _prefs.getString(key);
      return values.where((v) => v.name == name).firstOrNull;
    }

    return JobFilter(
      status: byName(JobStatus.values, _status),
      practitionerId: _prefs.getString(_practitioner),
      prosthetistId: _prefs.getString(_prosthetist),
      rework: byName(ReworkFilter.values, _rework) ?? ReworkFilter.all,
      overdueOnly: _prefs.getBool(_overdue) ?? false,
      archive: byName(ArchiveFilter.values, _archive) ?? ArchiveFilter.active,
    );
  }

  @override
  Future<void> save(JobFilter filter) async {
    Future<void> setOrRemove(String key, String? value) =>
        value == null ? _prefs.remove(key) : _prefs.setString(key, value);
    await setOrRemove(_status, filter.status?.name);
    await setOrRemove(_practitioner, filter.practitionerId);
    await setOrRemove(_prosthetist, filter.prosthetistId);
    await _prefs.setString(_rework, filter.rework.name);
    await _prefs.setBool(_overdue, filter.overdueOnly);
    await _prefs.setString(_archive, filter.archive.name);
  }
}
