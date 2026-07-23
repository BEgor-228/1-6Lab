# AGENTS.md

## Cursor Cloud specific instructions

### What this is
A single PHP 7.4 + PDO/PostgreSQL car‑dealership web app (custom MVC; Twig views;
mpdf/phpspreadsheet for reports). UI is in Russian. There is one app service plus a
PostgreSQL database. No tests and no linters are configured (only `php -l` for syntax).

### Services
- **Web app** (PHP 7.4). Front controller: `public/index.php`. Routes defined there
  (`/`, `/autoinfo`, `/table`, `/registration`, `/entrance`, `/profile`, `/my-orders`,
  `/messages`, `/download-report/{pdf,excel,csv}`).
- **PostgreSQL** (local install; DB `mydb`, role `user`/`password`). Required — the app
  opens a PDO connection on every request and dies if it is unavailable.

### Running (dev)
The update script already ran `composer install` and refreshed the case-shim symlinks
(see below). To start the stack:

```
sudo service postgresql start
php -S 0.0.0.0:8080 -t public public/index.php   # app at http://localhost:8080
```

`public/index.php` is used as the built-in-server router (there are no static assets in
`public/`, so all requests flow through it). The repo also ships a `Dockerfile` +
`docker-compose.yml` (Apache + `mod_rewrite` via `public/.htaccess`) — that is the
original intended runtime, but the plain PHP dev server above is simpler here.

### Database
Schema/seed live in `db/init.sql` (idempotent). The models expect tables `userinfo`,
`cars_inventory`, `carsales` — there are no migrations in the app itself. On a fresh
database (not needed if the snapshot already has it):

```
sudo -u postgres psql -c "CREATE ROLE \"user\" LOGIN PASSWORD 'password';"
sudo -u postgres createdb -O user mydb
sudo -u postgres psql -d mydb -f db/init.sql
sudo -u postgres psql -d mydb -c 'GRANT ALL ON ALL TABLES IN SCHEMA public TO "user"; GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO "user";'
```

`.env` (repo root, git-ignored) supplies DB credentials; copy from `.env.example`
(`DB_HOST=127.0.0.1` for the local Postgres).

### Non-obvious gotchas
- **Case-sensitive autoloading.** Namespaces are PascalCase (`App\Core`, `App\Models`,
  `App\Controllers`) but the directories are lowercase (`src/core`, `src/models`,
  `src/controllers`); `public/index.php` also references `Autoinfocontroller` while the
  file is `AutoinfoController.php`. On Linux (case-sensitive) PSR-4 autoloading fails.
  Case-shim symlinks (`src/Core`, `src/Models`, `src/Controllers`,
  `src/controllers/Autoinfocontroller.php`) fix this and are recreated by the update
  script. Do **not** run `composer dump-autoload --optimize` — the optimizer treats the
  mismatched case as non-PSR-4 and drops those classes (500 "Class not found"). Use the
  default (non-optimized) autoloader.
- **Composer on PHP 7.4.** Modern Composer blocks packages with security advisories, and
  every Twig ≤3.8 (the last to support 7.4) is flagged, so a default install resolves
  only Twig ≥3.27 which needs PHP 8.1 and fails. A global config
  `composer config --global policy.advisories.block false` is set so `composer install`
  can resolve the last 7.4-compatible versions (Twig 3.11, mpdf 8.3, phpspreadsheet 1.30).
- **mpdf temp dir.** PDF report generation writes to `./tmp` (git-ignored); it must exist
  and be writable.
- **Known app bug (not an env issue).** `public/index.php` double-wraps results that are
  already `Response` objects (`new Response($authController->register())`), so the POST
  `/registration` and `/entrance` success pages render serialized HTTP headers as plain
  text. The underlying data operations (register, login, order, reports) all work.
