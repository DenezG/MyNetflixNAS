# Sauvegarde

Chaque nuit à 4h, les configs et bases de données de `~/docker` sont sauvegardées, chiffrées, sur [Koofr](https://koofr.eu). Les médias ne sont pas sauvegardés : ils se retéléchargent.

## Pourquoi Koofr

- **Gratuit** : 10 Go offerts, largement assez pour des configs.
- **Européen** : entreprise slovène, soumise au RGPD.
- **Axé sur la confidentialité** : et de toute façon, tout est chiffré sur le serveur avant l'envoi. Koofr ne peut pas lire la sauvegarde.
- **Compatible avec rclone**, donc facile à automatiser.

## Comment ça marche

1. **Export des bases** : `mariadb-dump` pour RomM, `.backup` pour les bases SQLite (Jellyfin, Sonarr, Radarr...). Copier une base en cours d'utilisation peut la corrompre.
2. **Sauvegarde** : [restic](https://restic.net) chiffre, compresse et n'envoie que ce qui a changé, via [rclone](https://rclone.org/koofr/). Les caches et les logs sont exclus.
3. **Rétention** : 7 sauvegardes quotidiennes, 4 hebdomadaires et 6 mensuelles.
4. **Contrôle** : chaque dimanche, restic vérifie l'intégrité du dépôt.

## Mise en place

1. Créer un compte Koofr, puis un mot de passe d'application (Preferences > Password).
2. Installer restic et rclone, puis lancer `rclone config` (type `koofr`, nom `koofr`).
3. Choisir une clé de chiffrement et créer le dépôt :

```bash
export RESTIC_REPOSITORY=rclone:koofr:nas-backup
export RESTIC_PASSWORD_FILE=~/.restic-password
restic init
```

4. Lancer chaque nuit avec cron, après l'export des bases (certains fichiers demandent les droits root) :

```bash
restic backup ~/docker --exclude '*/cache' --exclude '*/logs'
restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
```

⚠️ Garder l'e-mail Koofr, le mot de passe d'application et la clé restic **hors du serveur** (gestionnaire de mots de passe). Sans la clé restic, la sauvegarde est illisible.

## Restaurer

```bash
restic snapshots                                           # lister les sauvegardes
restic restore latest --target /tmp/restore                # tout
restic restore latest --target /tmp/restore --include '*/docker/jellyfin'   # un seul dossier
```

Arrêter les conteneurs concernés, remettre les fichiers dans `~/docker`, réimporter les exports des bases, puis relancer les stacks.
