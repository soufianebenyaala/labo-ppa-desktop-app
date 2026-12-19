/// Columns recognised in an imported sheet, with the prototype's header
/// aliases (`COLS`, L533–539), already normalised.
enum ImportColumn {
  number([
    'n',
    'no',
    'num',
    'numero',
    'n dossier',
    'no dossier',
    'n de dossier',
    'numero dossier',
    'numero de dossier',
    'dossier',
    'reference',
    'ref',
  ]),
  patient([
    'patient',
    'patients',
    'nom',
    'nom patient',
    'nom du patient',
    'nom et prenom',
    'nom prenom',
    'patient initiales ou n de fiche',
  ]),
  firstName(['prenom', 'prenom patient', 'prenom du patient']),
  practitioner([
    'praticien',
    'medecin',
    'docteur',
    'dr',
    'dentiste',
    'medecin dentiste',
  ]),
  prosthetist(['prothesiste', 'prothesiste affecte', 'technicien']),
  upperType([
    'type sup',
    'type superieur',
    'type superieure',
    'prothese sup',
    'prothese superieure',
    'type',
    'type de prothese',
    'prothese',
  ]),
  upperTeeth([
    'dents sup',
    'nombre de dents sup',
    'dents superieures',
    'dents',
    'nombre de dents',
    'nb dents',
  ]),
  lowerType([
    'type inf',
    'type inferieur',
    'type inferieure',
    'prothese inf',
    'prothese inferieure',
  ]),
  lowerTeeth(['dents inf', 'nombre de dents inf', 'dents inferieures']),
  status(['statut', 'etat', 'status']),
  receivedDate([
    'reception',
    'date de reception',
    'date reception',
    'recu',
    'recu le',
    'date',
  ]),
  expectedDeliveryDate([
    'livraison prevue',
    'date de livraison',
    'date livraison',
    'livraison',
    'date prevue',
    'date de livraison prevue',
  ]),
  rework(['a refaire', 'refait', 'travail a refaire']),
  reworkReason(['motif', 'motif de la reprise', 'motif de reprise']);

  const ImportColumn(this.aliases);

  final List<String> aliases;

  /// Column whose aliases contain the normalised [header], if any.
  static ImportColumn? match(String normalizedHeader) {
    for (final column in values) {
      if (column.aliases.contains(normalizedHeader)) {
        return column;
      }
    }
    return null;
  }
}
