import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../../history/domain/entities/history_entry_draft.dart';
import '../../../history/domain/entities/history_event_type.dart';
import '../../../settings/domain/entities/operator.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../team/domain/entities/team_member.dart';
import '../../../team/domain/repositories/team_repository.dart';
import '../entities/job.dart';
import '../entities/job_draft.dart';
import '../repositories/job_repository.dart';
import '../rules/job_change_detector.dart';
import '../rules/job_draft_validator.dart';

/// Proposes the next automatic number (`PPA-NNNN`).
final class GetNextDossierNumber {
  const GetNextDossierNumber(this._jobs);

  final JobRepository _jobs;

  Future<Result<String>> call() => _jobs.nextDossierNumber();
}

/// Shared checks and helpers of [CreateJob] and [UpdateJob].
abstract base class _JobWriteUseCase {
  const _JobWriteUseCase(this.jobs, this.team, this.settings);

  final JobRepository jobs;
  final TeamRepository team;
  final SettingsRepository settings;

  /// Validates [draft]; [previous] is the stored dossier when editing, so
  /// an existing assignment to a now-inactive member may stay.
  Future<Result<(Map<String, TeamMember>, Operator)>> check(
    JobDraft draft, {
    Job? previous,
  }) async {
    final invalid = JobDraftValidator.validate(draft);
    if (invalid.isNotEmpty) {
      return Result.failure(invalid.first);
    }
    final exists = await jobs.dossierNumberExists(
      draft.dossierNumber,
      excludingId: previous?.id,
    );
    switch (exists) {
      case Err(:final failure):
        return Result.failure(failure);
      case Success(value: true):
        return Result.failure(
          DuplicateDossierNumberFailure(draft.dossierNumber),
        );
      case Success():
        break;
    }
    final members = await team.getAll();
    if (members case Err(:final failure)) {
      return Result.failure(failure);
    }
    final byId = {for (final m in members.valueOrNull!) m.id: m};
    for (final (field, id, previousId) in [
      (JobFields.practitioner, draft.practitionerId, previous?.practitionerId),
      (JobFields.prosthetist, draft.prosthetistId, previous?.prosthetistId),
    ]) {
      if (id == null || id == previousId) {
        continue;
      }
      final member = byId[id];
      if (member == null) {
        return Result.failure(NotFoundFailure('Team member $id'));
      }
      if (!member.isActive) {
        return Result.failure(
          ValidationFailure(
            field: field,
            code: ValidationCode.inactiveReference,
          ),
        );
      }
    }
    final loaded = await settings.load();
    return switch (loaded) {
      Err(:final failure) => Result.failure(failure),
      Success(value: final s) => Result.success((byId, s.operator)),
    };
  }

  static MemberNameResolver resolver(Map<String, TeamMember> members) =>
      (id) => id == null
      ? JobChangeDetector.noValue
      : members[id]?.fullName ?? JobChangeDetector.noValue;
}

/// Creates a dossier with its "Dossier créé…" history entry.
final class CreateJob extends _JobWriteUseCase {
  const CreateJob(super.jobs, super.team, super.settings);

  Future<Result<Job>> call(JobDraft input) async {
    final draft = input.normalized();
    final checked = await check(draft);
    switch (checked) {
      case Err(:final failure):
        return Result.failure(failure);
      case Success(value: (final members, final operator)):
        return jobs.create(
          draft,
          creation: JobChangeDetector.created(
            draft,
            _JobWriteUseCase.resolver(members),
          ),
          actor: operator,
        );
    }
  }
}

/// Saves a dossier's changes with one history entry per changed field.
final class UpdateJob extends _JobWriteUseCase {
  const UpdateJob(super.jobs, super.team, super.settings);

  Future<Result<Job>> call(String id, JobDraft input) async {
    final current = await jobs.getById(id);
    if (current case Err(:final failure)) {
      return Result.failure(failure);
    }
    final previous = current.valueOrNull!.job;
    final draft = input.normalized();
    final checked = await check(draft, previous: previous);
    switch (checked) {
      case Err(:final failure):
        return Result.failure(failure);
      case Success(value: (final members, final operator)):
        return jobs.update(
          id,
          draft,
          changes: JobChangeDetector.changes(
            previous,
            draft,
            _JobWriteUseCase.resolver(members),
          ),
          actor: operator,
        );
    }
  }
}

/// Archives (Q1: replaces deletion) or restores a dossier.
final class SetJobArchived {
  const SetJobArchived(this._jobs, this._settings);

  final JobRepository _jobs;
  final SettingsRepository _settings;

  Future<Result<Job>> call(String id, {required bool archived}) async {
    final loaded = await _settings.load();
    if (loaded case Err(:final failure)) {
      return Result.failure(failure);
    }
    return _jobs.setArchived(
      id,
      archived: archived,
      entry: HistoryEntryDraft(
        eventType: archived
            ? HistoryEventType.archived
            : HistoryEventType.unarchived,
        message: archived ? 'Dossier archivé' : 'Dossier désarchivé',
      ),
      actor: loaded.valueOrNull!.operator,
    );
  }
}
