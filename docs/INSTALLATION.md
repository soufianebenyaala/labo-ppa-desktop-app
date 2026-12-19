# Labo PPA – Installation (version de test interne)

Ce guide concerne la version de test **1.0.0** de *Labo PPA – Suivi des travaux*.
L'application fonctionne **entièrement hors ligne** : aucune connexion
Internet, aucun compte en ligne, aucune donnée envoyée à l'extérieur.

## 1. Configuration requise

- Windows 10 (version 1903 ou plus récente) ou Windows 11, 64 bits.
- Environ 100 Mo d'espace disque, plus la place des sauvegardes.

## 2. Récupérer le paquet

Chaque compilation réussie sur GitHub (onglet *Actions* → *CI* → la dernière
exécution) produit un artefact **labo-ppa-msix** qui contient `labo_ppa.msix`.

Ce paquet est signé avec un **certificat de test**. Windows ne le connaît
pas : il faut l'approuver une fois par ordinateur (étape 3). Un certificat de
production supprimera cette étape (tâche PKG-03).

## 3. Installer

1. Clic droit sur `labo_ppa.msix` → *Propriétés* → onglet *Signatures
   numériques* → sélectionner la signature → *Détails* → *Afficher le
   certificat* → *Installer un certificat…*.
2. Choisir *Ordinateur local*, puis *Placer tous les certificats dans le
   magasin suivant* → *Personnes autorisées* (Trusted People). Terminer.
3. Double-cliquer sur `labo_ppa.msix`, puis *Installer*.
4. L'application apparaît dans le menu Démarrer sous **Labo PPA – Suivi des
   travaux**.

## 4. Où sont les données ?

| Élément | Emplacement |
|---|---|
| Base de données | `labo_ppa.sqlite`, dans le dossier de données de l'application (chemin exact affiché dans *Paramètres → Base de données*) |
| Journal technique | dossier `logs` à côté de la base |
| Copie automatique | `Documents\Labo PPA\Sauvegardes\labo-ppa-copie-AAAA-MM-JJ.json`, une par jour, mise à jour après chaque modification, conservée 30 jours par défaut (dossier modifiable dans *Paramètres → Sauvegardes*) |

> **Important – paquet MSIX.** Avec un paquet MSIX, Windows range le dossier
> de données de l'application dans un espace privé au paquet
> (`%LOCALAPPDATA%\Packages\LaboPPA.SuiviDesTravaux_…\LocalCache\Roaming\Labo PPA\Labo PPA`).
> **Ce dossier est supprimé quand on désinstalle l'application.**
> Les sauvegardes, elles, sont dans *Documents* et ne sont jamais supprimées.

## 5. Avant de réinstaller, de désinstaller ou de changer d'ordinateur

1. Ouvrir l'application et attendre quelques secondes : en bas à gauche,
   *Copie automatique* affiche l'heure actuelle.
2. Vérifier dans *Documents\Labo PPA\Sauvegardes* que le fichier du jour
   `labo-ppa-copie-AAAA-MM-JJ.json` est bien là. Le copier sur une clé USB
   si vous changez d'ordinateur.
3. Désinstaller ou réinstaller.
4. Dans la nouvelle installation : *Paramètres → Restaurer une sauvegarde…*
   → choisir le fichier → **Remplacer toutes mes données**.

Une mise à jour (installer une version plus récente du même paquet) **garde**
les données ; seule la désinstallation les supprime.

## 6. Reprendre les données de l'ancienne version HTML

Dans l'ancienne version : *Sauvegarder* (fichier `.json`). Dans Labo PPA :
*Paramètres → Restaurer une sauvegarde…* → choisir ce fichier. L'aperçu
indique les corrections faites (numéros en double renumérotés, anciens
statuts convertis…). Choisir **Remplacer toutes mes données** sur une
installation neuve, ou **Ajouter à mes données** pour fusionner.

## 7. Vérification après installation (liste de contrôle manuelle)

- [ ] Débrancher le réseau (Wi-Fi coupé) : l'application démarre et fonctionne.
- [ ] Créer un dossier, fermer l'application, la rouvrir : le dossier est là.
- [ ] Après une modification, le fichier `labo-ppa-copie-…json` du jour apparaît dans `Documents\Labo PPA\Sauvegardes`.
- [ ] *Paramètres → Base de données* affiche le chemin et la taille de la base.
- [ ] Testé sur Windows 10 : ☐  Testé sur Windows 11 : ☐

## 8. Compiler le paquet soi-même (développeurs)

```
flutter build windows --release
dart run msix:create --build-windows false
```

Pour signer avec un vrai certificat, ajouter
`--certificate-path chemin\vers\certificat.pfx --certificate-password …`.
Ne jamais enregistrer le certificat ni son mot de passe dans le dépôt.
