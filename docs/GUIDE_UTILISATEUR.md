# Labo PPA – Guide d'utilisation

*Labo PPA – Suivi des travaux*, version 1.0.0. L'application fonctionne
entièrement **hors ligne** : toutes les données restent sur cet ordinateur.

## 1. Au démarrage

- Le menu de gauche donne accès aux sept pages : **Tableau de bord**,
  **Dossiers**, **Équipe**, **Types de prothèses**, **Statistiques**,
  **Historique**, **Paramètres**.
- En bas du menu, choisissez **qui travaille** (Chef ou un membre actif de
  l'équipe). Ce nom est enregistré dans l'historique de chaque modification.
- En bas du menu, **Copie automatique** affiche l'heure de la dernière copie de vos données.

## 2. Première utilisation

1. **Équipe** : ajoutez les praticiens et les prothésistes.
2. **Types de prothèses** : six types sont déjà prêts (PPA résine, PPA
   métallique (châssis), Réparation, Rebasage, Ajout de dent, Valplast /
   flexible). Ajoutez ou renommez-en si besoin.
3. Si vous aviez l'ancienne version HTML, reprenez ses données
   (voir *INSTALLATION.md*, section 6).

## 3. Travail quotidien : les dossiers

### Créer un dossier
**Dossiers → Nouveau dossier** (ou **Ctrl+N**). Le numéro `PPA-0001`,
`PPA-0002`… est proposé automatiquement. Seul le **patient** (initiales ou
n° de fiche) est obligatoire. Indiquez la prothèse supérieure et/ou
inférieure avec le nombre de dents, le praticien, le prothésiste, la date
de réception et la livraison prévue. **Ctrl+S** enregistre, **Échap**
annule (une confirmation est demandée si le formulaire a été modifié).

### Suivre un dossier
Cliquez sur une ligne pour ouvrir le dossier. Vous pouvez y :
- changer le **statut** : Reçu → En cours → Terminé (dans n'importe quel ordre) ;
- **réaffecter** le dossier à un autre prothésiste ;
- le marquer **à refaire** (motif facultatif) ;
- le **modifier** ou l'**archiver**. Un dossier n'est jamais supprimé :
  archivé, il disparaît de la liste normale mais reste consultable avec le
  filtre **Archives**, et peut être désarchivé.

Chaque changement est inscrit dans l'historique du dossier, avec la date et
le nom de la personne qui travaillait.

### Rechercher et filtrer
Au-dessus de la liste : n° de dossier (**Ctrl+F** pour y aller directement),
patient, statut, praticien, prothésiste, reprises, archives et **En retard
seulement**. Les filtres sont **retenus** : en revenant sur la page, ou au
prochain démarrage, vous retrouvez la même sélection. **Effacer les
filtres** revient à la liste complète.

Un dossier est **en retard** quand sa livraison prévue est passée et qu'il
n'est pas terminé ; la date s'affiche alors en rouge.

## 4. Équipe et types

- Un membre **désactivé** ne peut plus recevoir de nouveaux dossiers, mais
  ses anciens dossiers gardent son nom. Il peut être réactivé à tout moment.
- Le nombre de dossiers d'un membre ouvre la liste de ses dossiers.
- Renommer un type ne change pas les anciens dossiers : ils gardent le nom
  du type au moment de leur création.

## 5. Tableau de bord et statistiques

- **Tableau de bord** : totaux par statut, dossiers en retard, à refaire,
  derniers dossiers, prochaines livraisons, charge par prothésiste.
- **Statistiques** : choisissez la période (tout, ce mois, ce trimestre,
  cette année, ou des dates précises ; la période porte sur la date de
  réception). Répartition par statut, praticien, prothésiste et type,
  taux de reprise et motifs, retards.

## 6. Historique

La page **Historique** liste tous les événements, du plus récent au plus
ancien. On peut filtrer par période, type d'événement, n° de dossier ou
personne. Cliquer sur un événement ouvre le dossier. L'historique ne peut
pas être modifié ni effacé.

## 7. Sauvegarde et restauration

- Il n'y a rien à faire : une **copie automatique** est enregistrée au
  démarrage et quelques secondes après chaque modification, dans
  `Documents\Labo PPA\Sauvegardes` (dossier modifiable dans
  **Paramètres**). Un fichier par jour, `labo-ppa-copie-AAAA-MM-JJ.json`,
  gardé 30 jours. L'heure de la dernière copie s'affiche en bas à gauche.
- Si la copie échoue, un cadre rouge l'indique avec un bouton **Réessayer**.
- **Paramètres → Restaurer une sauvegarde…** : choisissez le fichier, lisez
  l'aperçu, puis **Ajouter à mes données** ou **Remplacer toutes mes
  données** (double confirmation). Rien n'est modifié avant votre accord.

Conseil : copiez régulièrement la dernière copie automatique sur une clé USB. Désinstaller
l'application efface ses données (voir *INSTALLATION.md*, section 5).

## 8. Importer depuis Excel

**Dossiers → Importer…** accepte un fichier `.xlsx` ou `.csv` avec une
ligne de titres. Seule la colonne **Patient** est obligatoire ; les autres
(N°, Praticien, Prothésiste, types, dents, dates, statut, reprise…) sont
reconnues par leur nom. **Télécharger un modèle** fournit un fichier prêt à
remplir.

Avant d'importer, un aperçu montre les dossiers ajoutés, mis à jour, les
personnes et types qui seront créés, et les lignes refusées. Choisissez :
- **Ajouter les nouveaux et mettre à jour ceux de même n°** ;
- **Ajouter seulement les nouveaux** ;
- **Remplacer toute la liste actuelle** : les dossiers absents du fichier
  sont **archivés**, jamais supprimés.

Une sauvegarde est faite juste avant chaque import ; **Annuler l'import**
remet les données comme avant.

## 9. Exporter et imprimer

**Dossiers → Exporter / imprimer…** : tous les dossiers ou ceux d'un seul
praticien, avec ou sans les archivés. Ensuite :
- **Excel** : fichier `.xlsx` (avec une feuille *Historique* pour l'export
  complet) ;
- **PDF** : rapport A4 paysage ;
- **Imprimer** : ouvre la fenêtre d'impression de Windows.

## 10. Raccourcis clavier

| Raccourci | Où | Action |
|---|---|---|
| Ctrl+N | Dossiers | Nouveau dossier |
| Ctrl+F | Dossiers | Aller à la recherche par n° de dossier |
| Entrée / Espace | Liste des dossiers | Ouvrir le dossier sélectionné (Tab pour se déplacer) |
| Ctrl+S | Formulaires | Enregistrer |
| Échap | Formulaires | Annuler |
