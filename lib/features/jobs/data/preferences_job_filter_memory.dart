import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/job_filter.dart';
import '../domain/entities/job_status.dart';
import '../domain/repositories/job_filter_memory.dart';

/// [JobFilterMemory] in the local preferences file (`shared_preferences`,
/// stored next to the app data on Windows; never sent anywhere).
final class PreferencesJobFilterMemory implements JobFilterMemory {
  PreferencesJobFilterMemory(this._prefs, {this.prefix = ''});

  /// Keeps the development copy's preferences apart (`dev.`).
  final String prefix;

  String get _status => '${prefix}jobs.filter.status';
  String get _practitioner => '${prefix}jobs.filter.practitioner';
  String get _prosthetist => '${prefix}jobs.filter.prosthetist';
  String get _rework => '${prefix}jobs.filter.rework';
  String get _overdue => '${prefix}jobs.filter.overdue';
  String get _archive => '${prefix}jobs.filter.archive';
  Set<String> get keys => _keysFor(prefix);

  final SharedPreferencesWithCache _prefs;

  static Future<PreferencesJobFilterMemory> create({String prefix = ''}) async {
    return PreferencesJobFilterMemory(
      await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: _keysFor(prefix),
        ),
      ),
      prefix: prefix,
    );
  }

  static Set<String> _keysFor(String prefix) => {
    for (final name in const [
      'status',
      'practitioner',
      'prosthetist',
      'rework',
      'overdue',
      'archive',
    ])
      '${prefix}jobs.filter.$name',
  };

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
