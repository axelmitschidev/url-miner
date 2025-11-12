# 🚀 Lancer l’app Symfony avec Docker (PHP-FPM + Nginx)

Ce guide explique **comment démarrer l’application en DEV et en PROD**, et liste les **commandes utiles** au quotidien.

---

## 🧰 Prérequis
- **Docker** & **Docker Compose** (v2)
- Ports libres : `8080` (dev) et/ou `80` (prod)

---

## 📁 Fichiers importants
- `docker-compose.yml` (mode **dev**) — services **php** & **nginx**, monte le code et la conf Nginx.  
- `docker-compose.prod.yml` (mode **prod**) — services **php** & **web**, sans montage du code.  
- `Dockerfile` (multi-stage) — cibles `dev` et `prod`.  
- `docker/nginx/default.conf` — configuration Nginx.

> Notes basées sur vos fichiers :
> - En **dev**, le service Nginx s’appelle **`nginx`**, expose `8080:80`, et monte `./docker/nginx/default.conf`.  
> - En **prod**, le service web s’appelle **`web`** et Nginx monte `./.docker/nginx/default.conf` + `./public`.  
> - En **dev**, `php` charge `.env` et `.env.dev` automatiquement.

---

## 🟢 Démarrage rapide (DEV)
1) Construire et lancer en arrière-plan :  
```bash
docker compose up -d --build
```
2) Ouvrir l’application :  
```
http://localhost:8080
```
3) (Optionnel) Voir les logs en direct :  
```bash
docker compose logs -f nginx php
```

> En dev, le code du projet est monté en volume : toutes vos modifications sont visibles immédiatement.

---

## 🔵 Démarrage (PROD local / preview)
> Utilise `docker-compose.prod.yml` et l’image PHP **prod** (code copié dans l’image, OPcache activé).

```bash
docker compose -f docker-compose.prod.yml up -d --build
# Accès (si vous mappez le port 80)
open http://localhost:80
```

**Arrêt :**
```bash
docker compose -f docker-compose.prod.yml down
```

---

## 🧱 Services & réseau
- **php** : PHP-FPM 8.x — exécute Symfony.
- **nginx** / **web** : Nginx — sert les assets statiques et envoie `/index.php` vers PHP-FPM.
- Les conteneurs se résolvent par **nom de service** via le réseau Docker (`fastcgi_pass php:9000` côté Nginx).

---

## ⚙️ Variables d’environnement (DEV)
En dev, `php` charge automatiquement **`.env`** et **`.env.dev`**.  
Vous pouvez surcharger des variables à l’exécution, par exemple :

```bash
APP_ENV=dev XDEBUG_MODE=debug docker compose up -d --build
```

- `XDEBUG_MODE` : `off` (défaut) ou `debug` pour activer Xdebug.  
- Exemple d’inspection :  
  ```bash
  docker compose exec php php -i | grep -i xdebug
  ```

---

## 🧪 Commandes courantes

### Composer
```bash
docker compose exec php composer install
docker compose exec php composer update
```

### Console Symfony
```bash
docker compose exec php php bin/console
docker compose exec php php bin/console cache:clear
docker compose exec php php bin/console about
```

### Doctrine (si utilisé)
```bash
docker compose exec php php bin/console doctrine:database:create --if-not-exists
docker compose exec php php bin/console doctrine:migrations:migrate -n
docker compose exec php php bin/console doctrine:schema:validate
```

### Fixtures (si présent)
```bash
docker compose exec php php bin/console doctrine:fixtures:load -n
```

### Tests (si PHPUnit installé)
```bash
docker compose exec php ./vendor/bin/phpunit
```

### Shell dans les conteneurs
```bash
docker compose exec php sh     # ou bash si présent
docker compose exec nginx sh
```

---

## 🧹 Cycle de vie Docker
```bash
# Rebuild (après changement du Dockerfile ou Composer)
docker compose up -d --build

# Arrêt & suppression des conteneurs (conserve les volumes)
docker compose down

# Arrêt + volumes (ATTENTION : efface les données persistantes)
docker compose down -v

# Logs en direct
docker compose logs -f

# Lister / nettoyer les volumes inutilisés
docker volume ls
docker volume prune
```

---

## 🧯 Dépannage (FAQ)

### 1) 502 Bad Gateway
- Vérifier que `php` est up : `docker compose ps`
- Voir les logs : `docker compose logs -f php nginx`
- Confirmer que Nginx pointe vers `php:9000` (FastCGI) et que la racine est `public/`.

### 2) Conflit de port 8080 déjà utilisé
- Soit arrêter le service qui l’utilise, soit modifier le mapping dans `docker-compose.yml` :
  ```yaml
  ports:
    - "8081:80"
  ```

### 3) Permissions de fichiers
- Le conteneur `php` écrit parfois des fichiers (cache/logs).  
  Si besoin : `docker compose exec php sh -lc 'chown -R www-data:www-data var'`  
  (ou ajustez l’UID/GID dans le Dockerfile pour matcher votre hôte).

### 4) Xdebug ne se déclenche pas
- Lancer compose avec `XDEBUG_MODE=debug`.
- IDE : écouter sur le port 9003 (par défaut pour Xdebug v3).
- Vérifier la variable `xdebug.client_host` (dev.ini).

---

## 🛡️ Bonnes pratiques
- **Nginx en lecture seule** : on monte le code en `:ro` côté Nginx (sécurité).  
- **En prod**, ne montez pas le code : utilisez l’image **prod** (immuable), exposez seulement `public/`.  
- **OPcache activé** en prod (`validate_timestamps=0`) pour de meilleures performances.

---

## 🗺️ Récap des URL
- **DEV** : http://localhost:8080  
- **Mailhog** (si présent) : http://localhost:8025  
- **PROD local** : http://localhost:80

---

## 📎 Annexes

### Exemples utiles
- Purge du cache en prod :  
  ```bash
  docker compose -f docker-compose.prod.yml exec php php bin/console cache:clear --no-warmup
  docker compose -f docker-compose.prod.yml exec php php bin/console cache:warmup
  ```

- Lancer une commande ponctuelle dans le conteneur PHP dev :  
  ```bash
  docker compose run --rm php php -v
  ```

---

## ✅ Checklist avant commit
- [ ] L’app démarre en dev (`docker compose up -d --build`).
- [ ] L’URL http://localhost:8080 répond.
- [ ] `bin/console about` OK.
- [ ] (Optionnel) Migrations Doctrine appliquées.
- [ ] (Prod) Build de l’image `prod` OK et lancement via `docker-compose.prod.yml` OK.

---

Bon dev ✨
