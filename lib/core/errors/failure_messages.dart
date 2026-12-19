import 'failures.dart';

/// French, user-facing message for a [Failure].
///
/// This is the single place where failures are translated for the UI.
String failureMessage(Failure failure) => switch (failure) {
  ValidationFailure(:final code) => _validationMessage(code),
  DuplicateDossierNumberFailure(:final dossierNumber) =>
    'Le numéro de dossier « $dossierNumber » existe déjà.',
  NotFoundFailure() => 'Élément introuvable. Il a peut-être été archivé.',
  DatabaseFailure() =>
    'Erreur de la base de données locale. Rien n’a été modifié. '
        'Réessayez, puis faites une sauvegarde si le problème persiste.',
  IncompatibleDatabaseVersionFailure() =>
    'Ces données ont été enregistrées par une version plus récente de '
        'Labo PPA. Installez cette version pour les ouvrir. Rien n’a été '
        'modifié.',
  FileAccessFailure(:final path) =>
    path == null
        ? 'Impossible de lire ou d’écrire le fichier.'
        : 'Impossible de lire ou d’écrire le fichier « $path ».',
  ImportFormatFailure(:final problem) => switch (problem) {
    ImportProblem.oldOrProtected =>
      'Ce fichier est un ancien format Excel (.xls) ou il est protégé par '
          'un mot de passe. Dans Excel, enregistrez-le en .xlsx sans mot de '
          'passe.',
    ImportProblem.noPatientColumn =>
      'Colonne « Patient » introuvable. Vérifiez les titres des colonnes ou '
          'utilisez le modèle.',
    ImportProblem.unreadable =>
      'Ce fichier n’a pas pu être lu. Rien n’a été modifié.',
  },
  BackupFormatFailure(:final reason) =>
    reason == null
        ? 'Ce fichier n’est pas une sauvegarde valide de Labo PPA. Rien n’a '
              'été modifié.'
        : 'Ce fichier n’est pas une sauvegarde valide de Labo PPA : $reason '
              'Rien n’a été modifié.',
  UnsupportedBackupVersionFailure() =>
    'Cette sauvegarde a été créée par une version plus récente de '
        'Labo PPA. Mettez l’application à jour pour la restaurer.',
  UnexpectedFailure() =>
    'Une erreur inattendue s’est produite. Rien n’a été modifié.',
};

String _validationMessage(ValidationCode code) => switch (code) {
  ValidationCode.required => 'Ce champ est obligatoire.',
  ValidationCode.tooLong => 'Ce texte est trop long.',
  ValidationCode.outOfRange => 'Valeur hors des limites autorisées.',
  ValidationCode.invalidFormat => 'Format invalide.',
  ValidationCode.duplicate => 'Cette valeur existe déjà.',
  ValidationCode.inactiveReference =>
    'Cet élément est désactivé et ne peut plus être choisi.',
};
