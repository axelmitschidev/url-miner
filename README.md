# :pick: URL Miner — Extracteur d'URLs

Outil d'extraction et d'analyse d'URLs construit avec Symfony 7.3 et PHP 8.4, conteneurise avec Docker.

---

## :wrench: Stack technique

| Couche | Technologie |
|--------|-------------|
| Langage | PHP 8.4 |
| Framework | Symfony 7.3 |
| Serveur web | Nginx (reverse proxy) + PHP-FPM |
| Conteneurisation | Docker + Docker Compose |

---

## :clipboard: Prerequis

- **Docker** et **Docker Compose** (v2)
- Port libre : `8080` (dev)

---

## :rocket: Installation et lancement

### Mode developpement

1. **Construire et demarrer les conteneurs :**
   ```bash
   docker compose up -d --build
   ```

2. **Installer les dependances Composer (si necessaire) :**
   ```bash
   docker compose exec php composer install
   ```

3. **Acceder a l'application :** http://localhost:8080

### Mode production

1. **Construire et demarrer :**
   ```bash
   docker compose -f docker-compose.prod.yml up -d --build
   ```

2. **Acceder a l'application :** http://localhost:80

### Arreter les conteneurs

```bash
docker compose down
```

---

## :gear: Variables d'environnement

Les variables sont definies dans `.env` et `.env.dev` :

| Variable | Description |
|----------|-------------|
| `APP_ENV` | Environnement Symfony (`dev` / `prod`) |
| `APP_SECRET` | Secret applicatif Symfony |
| `XDEBUG_MODE` | Mode Xdebug (`off` par defaut, `debug` pour activer) |

---

## :building_construction: Architecture des services

| Service | Role |
|---------|------|
| **php** | PHP-FPM 8.4 — execute l'application Symfony |
| **nginx** | Nginx — sert les assets statiques et proxy vers PHP-FPM |

Le conteneur Nginx communique avec PHP-FPM via FastCGI (`php:9000`).

---

## :sparkles: Fonctionnalites principales

- Extraction et analyse d'URLs a partir de contenus textuels
- Architecture legere et performante avec PHP-FPM et Nginx
- Environnements dev et prod Dockerises
- Xdebug pre-configure pour le developpement

---

## :test_tube: Commandes utiles

```bash
# Console Symfony
docker compose exec php php bin/console

# Vider le cache
docker compose exec php php bin/console cache:clear

# Activer Xdebug
XDEBUG_MODE=debug docker compose up -d --build

# Verifier l'etat de Xdebug
docker compose exec php php -i | grep -i xdebug

# Shell dans le conteneur PHP
docker compose exec php sh
```

---

## :file_folder: Structure du projet

```
url-miner/
├── bin/                     # Console Symfony
├── config/                  # Configuration Symfony (services, packages, routes)
├── docker/
│   ├── nginx/default.conf   # Configuration Nginx
│   └── php/conf.d/          # Configuration PHP (dev.ini, opcache.ini)
├── public/                  # Point d'entree web (index.php)
├── src/
│   ├── Controller/          # Controleurs HTTP
│   └── Kernel.php           # Kernel Symfony
├── docker-compose.yml       # Docker Compose (dev)
├── Dockerfile               # Image multi-stage (PHP-FPM)
└── composer.json             # Dependances PHP
```
