# 🎬 My Netflix

Stack multimédia auto-hébergée tournant sur Ubuntu Server avec Docker.

<img width="934" height="776" alt="image" src="https://github.com/user-attachments/assets/38989cc2-b022-4070-a60a-e34aab30a283" />

<img width="1866" height="952" alt="image" src="https://github.com/user-attachments/assets/be42f295-79cd-48d5-84f6-caf088356f8f" />

---


## Internet

* Freebox Pop avec fibre, branchée directement à la box pour maximiser la connexion (900mbs en upload et 900mbs en download) avec un cable de catégorie 6. 
* Faire une règle 20% seeding et 80% jeelyfin pour l'upload, donwload osef.
* Optimiser l'OS pour la connexion. 

---

## Securité

* En France Il y a l'Arcom qui peut mettre une ammende même si c'est rare (Hadopi finit Mai 2026 mais peut revenir si ils trouvent un moyen de contourner la loi), ils vont regarder le peer2peer donc qbittorrent, il faut donc mettre un VPN devant qbittorrent osef de jellyfin.
* Le VPN doit supporter le portforward afin que les autres utilisateurs se connectent facilement au port de notre qbittorrent
* Aussi niveau sécurité informatique pour mon réseau et pc, qbittorrent, Prowlarr et Portainer ne sont pas exposés sur Internet : ils sont accessibles uniquement en LAN / Tailscale.
* Ajouter fail2ban pour empêcher le brutforce de mes applications.


---

## Portainer et stacks

Lancer depuis le serveur le `docker-compose.yml` avec Portainer et Caddy. Ensuite, depuis Portainer (http://TS_IP:9000), lancer les autres stacks en collant le `.yml` de chaque dossier et les variables de son `.env.example` remplies.

<img width="1767" height="380" alt="image" src="https://github.com/user-attachments/assets/50bd97b3-823b-409b-a685-f8d5fcb4e9b3" />


## Hardware

SSD for OS and server, HDD for medias, HDD specialized for NAS like WD Red Plus.
<img width="894" height="319" alt="image" src="https://github.com/user-attachments/assets/5443f523-c161-430e-b772-87b04b9af343" />

processor i5 for transcodage is enough
PassMark ≈ 17,000 for a smooth single 4K transcode; ≈ 5,000 for 1080p.
<img width="760" height="80" alt="image" src="https://github.com/user-attachments/assets/5056db7b-6b08-448f-ac26-26e9446bc765" />
<img width="783" height="357" alt="image" src="https://github.com/user-attachments/assets/815d8b21-7435-4be2-9d63-8548b1586cea" />


4go RAM is enough
<img width="821" height="158" alt="image" src="https://github.com/user-attachments/assets/ed8b3eae-03d8-4f8c-b276-65f50efc2dd5" />

Un HP Prodesk mini serait idéale, il consomme peu et est plus adapté qu'un pc portable et dans des prix plus abordable.


## OS

Une fois le hardware acquis, le passer sur ubuntu server.
Si le Nas est un pc portable, bien indiqué à l'os de pouvoir se fermer et continuer de fonctionner et de ne pas dépasser les 60% de batterie afin de ne pas l'user.

---

## Services

| Service | Accès | Rôle | Dossier |
|---|---|---|---|
| Seerr | https://domaine.fr | Demandes de films/séries | `Media/` |
| Jellyfin | https://jellyfin.domaine.fr | Streaming multimédia | `Media/` |
| Sonarr | https://sonarr.domaine.fr | Gestion des séries | `Media/` |
| Radarr | https://radarr.domaine.fr | Gestion des films | `Media/` |
| Prowlarr | LAN / Tailscale, port 9696 | Gestion des indexeurs | `Media/` |
| Qbittorrent | LAN / Tailscale, port 8080 | Téléchargements (VPN) | `Media/` |
| slskd | https://slskd.domaine.fr | Client Soulseek piloté par Aurral (VPN) | `Media/` |
| Threadfin | https://live.domaine.fr | TV en direct (chaînes gratuites dans `Live/`) | `Media/` |
| Aurral | https://music.domaine.fr | Musique | `Music/` |
| Glance | https://home.domaine.fr | Dashboard de monitoring | `Dashboard/` |
| Kuma | https://status.domaine.fr | Infos ping de la stack | `Dashboard/` |
| RomM | https://retro.domaine.fr | Jeux rétro | `Retro/` |
| Actual Budget | https://budget.domaine.fr | Budget | `Budget/` |
| Overview Dash | https://budget-db.domaine.fr | Tableau de bord du budget | `Budget/` |
| AdventureLog | https://trip.domaine.fr | Carnet de voyages | `Travel/` |
| qbit_manage | - | Nettoyage et règles de partage de qBittorrent | `Qbit_manage/` |
| Portainer | Tailscale, port 9000 | Gestion de Docker | racine |

---

## Prérequis

- Ubuntu Server
- Docker + Docker Compose installés
- Ports 80 et 443 ouverts sur la box/routeur
- Domaine géré par Cloudflare
- Tailscale installé sur le serveur

---

## Installation

### 1. Installer Docker

```bash
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
newgrp docker
```

### 2. Créer les dossiers

```bash
mkdir -p ~/docker/{caddy/caddyfile,glance,glance-socket,iptv,slskd/scripts,qbit_manage/config}
sudo mkdir -p /mnt/data/Media/{Films,Series,Animes,Roms,aurral,Downloads/slskd/complete,Downloads/slskd/incomplete}
sudo chown -R $USER:$USER /mnt/data/Media
```

### 3. Copier les fichiers

| Fichier | Destination |
|---|---|
| `docker-compose.yml`, `.env.example` (en `.env`) | `~/docker/` |
| `Caddyfile` | `~/docker/caddy/caddyfile/` |
| `Dashboard/glance.yml` | `~/docker/glance/` |
| `Media/gluetun-port-forward.sh` | `~/docker/slskd/scripts/` |
| `Live/chaines-gratuites.m3u` | `~/docker/iptv/` |
| `Qbit_manage/config.yml.example` (en `config.yml`) | `~/docker/qbit_manage/config/` |

Dans le Caddyfile, remplacer `domaine.fr` et `HASH_A_REMPLACER` (`docker run --rm caddy caddy hash-password --plaintext 'motdepasse'`).

Pour que slskd reçoive le port ouvert par le VPN, `~/docker/slskd/slskd.yml` doit contenir :

```yaml
soulseek:
  listen_port: 50300
```

### 4. Lancer

```bash
cd ~/docker
docker compose up -d
```

Puis lancer les autres stacks dans Portainer, `Media` en premier.

---

## DNS Cloudflare

Enregistrements A pointant vers l'IP publique, à créer **avant** de lancer Caddy :

| Hôte | Proxy Cloudflare |
|---|---|
| `@`, `sonarr`, `radarr`, `status`, `home`, `slskd`, `budget`, `budget-db`, `trip` | Oui |
| `jellyfin`, `live`, `retro`, `music` | Non (DNS only) |

---

## Sauvegarde

Les configs sont sauvegardées chaque nuit, chiffrées avec restic, sur Koofr : gratuit (10 Go), européen et axé sur la confidentialité. Voir [Backup/README.md](Backup/README.md).

---

## Commandes utiles

### Gestion de la stack

```bash
# Démarrer tous les services
docker compose up -d

# Arrêter tous les services
docker compose down

# Redémarrer un service
docker restart sonarr

# Mettre à jour tous les services
docker compose pull
docker compose up -d
```

### Logs

```bash
# Voir les logs de Caddy (SSL, erreurs)
docker logs caddy

# Suivre les logs en temps réel
docker logs -f caddy

# Logs d'un service spécifique
docker logs sonarr
```

### Monitoring

```bash
# Voir l'état de tous les containers
docker ps

# Voir la consommation RAM/CPU
docker stats
```

---

## Configuration initiale des services

### 1. Prowlarr → Sonarr/Radarr
1. Aller sur http://LAN_IP:9696
2. Ajouter les indexeurs (trackers de torrents...)
3. Settings → Apps → Ajouter Sonarr et Radarr

### 2. Sonarr/Radarr → Qbittorrent
1. Aller sur https://sonarr.domaine.fr
2. Settings → Download Clients → Ajouter Qbittorrent
3. Host : `gluetun`, Port : `8080`

### 3. Seerr → Sonarr/Radarr
1. Aller sur https://domaine.fr
2. Connecter le compte Plex ou configurer manuellement
3. Ajouter Sonarr (host: `sonarr`, port: `8989`)
4. Ajouter Radarr (host: `radarr`, port: `7878`)

### 4. Jellyfin
1. Aller sur https://jellyfin.domaine.fr
2. Ajouter une bibliothèque Films → `/Media/Films`
3. Ajouter une bibliothèque Séries → `/Media/Series`
4. Ajouter une bibliothèque Animés → `/Media/Animes`
5. Ajouter l'extension Fanart.tv

---

## Mise à jour

```bash
cd ~/docker
docker compose pull        # Télécharge les nouvelles images
docker compose up -d       # Recrée les containers mis à jour
docker image prune -f      # Supprime les anciennes images
```
