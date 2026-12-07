# Nginx + php-fpm + nodejs

**Riwayat scan CVE image ini: [CVE-History.md](CVE-History.md)** — ringkasan terakhir:

<!-- cve-summary:start -->
Diperbarui otomatis: **2026-12-07** (workflow `security-scan.yml`, sumber: `CVE-History.md`)

| Image | Digest | Alpine | CVE unik | CRITICAL | HIGH | MEDIUM | LOW | Ada patch |
|---|---|---|---|---|---|---|---|---|
| `ferilagi/webserver:latest` | `d6f307b03ded` | alpine 3.23.7 | 209 | 6 | 118 | 68 | 17 | 209 |
| `ferilagi/webserver:php8.4.27` | `1cf4bd8a319d` | alpine 3.23.7 | 166 | 6 | 92 | 52 | 16 | 166 |

Detail per CVE, paket terdampak (dengan asal paket), dan riwayat: **[CVE-History.md](CVE-History.md)**
<!-- cve-summary:end -->

Based on php:8.4.27-fpm-alpine3.23, node:26.12.1-alpine3.23 (nodejs is needed by a lot of php frameworks),

- Since `php8.4.1_node23.3.0`, PHP `brotli` module is added and `swoole` module is removed (it doesn't support 8.4 by now).
- Since `php8.3.6_node22.1.0`, PHP `imagick` module is added.
- Since `php8.2.8_node20.5.0`, PHP `mongodb` module is added and `GD` module's JPEG and FreeType support are enabled.
- Since `php8.1.8_node18.4.0`, PHP `amqp` module is added.
- Since `php8.1.10_node18.8.0`, PHP `swoole` module is added.
- Since `php8.1.12`, added `_withoutNodejs` build for some pure PHP API frameworks like [Lumen](https://lumen.laravel.com)

**Tags:**

- latest, php8.3.0_node21.3.0, php8.3.0_withoutNodejs (2023-12-04 alpine3.18) **Note: PHP version is 8.3 now!**
- php8.2.12_node21.1.0, php8.2.12_withoutNodejs (2023-11-03 alpine3.18)
- php8.2.11_node20.8.0, php8.2.11_withoutNodejs (2023-10-09 alpine3.18)
- php8.2.10_node20.6.0, php8.2.10_withoutNodejs (2023-09-08 alpine3.18)
- php8.2.8_node20.5.0, php8.2.8_withoutNodejs (2023-08-03 alpine3.17)
- php8.2.7_node20.3.1, php8.2.7_withoutNodejs (2023-07-03 alpine3.17)
- php8.2.6_node20.2.0, php8.2.6_withoutNodejs (2023-06-07 alpine3.17)
- php8.2.5_node20.1.0, php8.2.5_withoutNodejs (2023-05-08 alpine3.17)
- php8.2.4_node19.8.1, php8.2.4_withoutNodejs (2023-04-10 alpine3.17)
- php8.2.3_node19.7.0, php8.2.3_withoutNodejs (2023-03-06 alpine3.17)
- php8.2.2_node19.6.0, php8.2.2_withoutNodejs (2023-02-06 alpine3.17)
- php8.2.0_node19.3.0, php8.2.0_withoutNodejs (2023-01-05 alpine3.17) **Note: PHP version is 8.2 now!**
- php8.1.13_node19.2.0, php8.1.13_withoutNodejs (2022-12-06 alpine3.16)
- php8.1.12_node19.0.0, php8.1.12_withoutNodejs (2022-11-07 alpine3.16)
- php8.1.11_node18.10.0 (2022-10-13 alpine3.16)
- php8.1.10_node18.8.0 (2022-09-06 alpine3.16)
- php8.1.9_node18.7.0 (2022-08-11 alpine3.16)
- php8.1.8_node18.4.0 (2022-07-08 alpine3.16)
- php8.1.6_node18.2.0 (2022-06-06 alpine3.15)
- php8.1.5_node18.1.0 (2022-05-07)
- php8.1.4_node17.8 (2022-04-10)
- php8.1.3_node17 (2022-03-07)
- php8.0.13_node17 (2022-03-07)
- php8_node15 (2022-03-07)

**NOTE** If you are upgrading from PHP **8.0 to 8.1**, **8.1 to 8.2** or **8.2 to 8.3**, you may need to run `composer update` to upgrade php packages, because some packages under 8.0/8.1/8.2 are not supported in 8.1/8.2/8.3

```
# php -v
PHP 8.3.0 (cli) (built: Nov 30 2023 23:39:07) (NTS)
Copyright (c) The PHP Group
Zend Engine v4.3.0, Copyright (c) Zend Technologies
    with Zend OPcache v8.3.0, Copyright (c), by Zend Technologies

# node -v
v21.3.0

# nginx -v
nginx version: nginx/1.25.3
```

## PHP Modules

In this image it contains following PHP modules:

```
# Modules
[PHP Modules]
bcmath amqp Core ctype curl date dom exif fileinfo filter ftp gd hash iconv igbinary imap intl json ldap libxml mbstring memcached mongodb
msgpack mysqli mysqlnd openssl pcre PDO pdo_mysql pdo_pgsql pdo_sqlite pgsql Phar posix random readline redis Reflection session SimpleXML soap sockets sodium SPL sqlite3 standard
swoole tokenizer xml xmlreader xmlwriter Zend OPcache zip zlib

[Zend Modules]
Zend OPcache


# php -r "echo sprintf(\"GD SUPPORT %s\n\", json_encode(gd_info()));"
GD SUPPORT {"GD Version":"bundled (2.1.0 compatible)","FreeType Support":true,"FreeType Linkage":"with freetype","GIF Read Support":true,"GIF Create Support":true,"JPEG Support":true,"PNG Support":true,"WBMP Support":true,"XPM Support":false,"XBM Support":true,"WebP Support":true,"BMP Support":true,"AVIF Support":false,"TGA Read Support":true,"JIS-mapped Japanese Font Support":false}
```

## How to use

For example, use this docker image to deploy a **Laravel 10** project.

Dockerfile:

```dockerfile
FROM ferilagi/invis:latest

# copy source code
COPY ./conf/www /var/www/html

# If there is a conf folder under /var/www/html, the start.sh will
# copy conf/nginx.conf to /etc/nginx/nginx.conf
# copy conf/nginx-site.conf to /etc/nginx/conf.d/default.conf
# copy conf/nginx-site-ssl.conf to /etc/nginx/conf.d/default-ssl.conf

# copy ssl cert files
COPY ./conf/ssl /etc/nginx/ssl

# China alpine mirror: mirrors.ustc.edu.cn
ARG APKMIRROR=""

# start.sh will set desired timezone with $TZ
ENV TZ Asia/Jakarta

# Php composer mirror: https://mirrors.cloud.tencent.com/composer/
ENV COMPOSERMIRROR=""
# Npm mirror: https://registry.npmmirror.com
ENV NPMMIRROR=""

# start.sh will replace default web root from /var/www/html to $WEBROOT
ENV WEBROOT /var/www/html/public

# start.sh will use redis as session store with docker container name $PHP_REDIS_SESSION_HOST
ENV PHP_REDIS_SESSION_HOST redis

# start.sh will create laravel storage folder structure if $CREATE_LARAVEL_STORAGE = 1
ENV CREATE_LARAVEL_STORAGE "1"

# download required node/php packages,
# some node modules need gcc/g++ to build
RUN if [[ "$APKMIRROR" != "" ]]; then sed -i "s/dl-cdn.alpinelinux.org/${APKMIRROR}/g" /etc/apk/repositories ; fi\
    && apk add --no-cache --virtual .build-deps gcc g++ libc-dev make \
    # set preferred npm mirror
    && cd /usr/local \
    && if [[ "$NPMMIRROR" != "" ]]; then npm config set registry ${NPMMIRROR}; fi \
    && npm config set registry $NPMMIRROR \
    && cd /var/www/html \
    # install node modules
    && npm install \
    # install php composer packages
    && if [[ "$COMPOSERMIRROR" != "" ]]; then composer config -g repos.packagist composer ${COMPOSERMIRROR}; fi \
    && composer install \
    # clean
    && apk del .build-deps \
    # build js/css
    && npm run dev \
    # set .env
    && cp .env.test .env \
    # change /var/www/html user/group
    && chown -Rf nginx.nginx /var/www/html
```

You may check [start.sh](https://github.com/tangramor/nginx-php8-fpm/blob/master/start.sh) for more information about what it can do.

### Develop with this image

Another example to develop with this image for a **Laravel 9** project, you may modify the `docker-compose.yml` of your project.

Here we only modified fields `image` and `environment` under `services -> laravel.test`.

Make sure you have correct environment parameters set:

```yaml
# For more information: https://laravel.com/docs/sail
version: "3"
services:
  laravel.test:
    image: ferilagi/invis:{tagname}
    environment:
      TZ: "Asia/Jakarta"
      WEBROOT: "/var/www/html/public"
      PHP_REDIS_SESSION_HOST: "redis"
      CREATE_LARAVEL_STORAGE: "1"
      COMPOSERMIRROR: "https://mirrors.cloud.tencent.com/composer/"
      NPMMIRROR: "https://registry.npmmirror.com"
    ports:
      - "${APP_PORT:-80}:80"
    extra_hosts:
      - "host.docker.internal:host-gateway"
    volumes:
      # you need to put your website into this folder ./conf/www or edit as u wish
      - "./conf/www:/var/www/html"
      - "./conf/nginx:/etc/nginx/conf.d"
      # if you need add config to supervisor.d uncomment this line below
      # - './conf/supervisor:/etc/supervisor/conf.d'
      # if you want use https service and have cert, put to this folder and uncomment this line below
      # - './conf/ssl:/etc/nginx/ssl'
    networks:
      - sail
    depends_on:
      - mysql
      - redis
      - meilisearch
      - selenium
  mysql:
    image: "mysql/mysql-server:8.0"
    ports:
      - "${FORWARD_DB_PORT:-3306}:3306"
    environment:
      MYSQL_ROOT_PASSWORD: "${DB_PASSWORD}"
      MYSQL_ROOT_HOST: "%"
      MYSQL_DATABASE: "${DB_DATABASE}"
      MYSQL_USER: "${DB_USERNAME}"
      MYSQL_PASSWORD: "${DB_PASSWORD}"
      MYSQL_ALLOW_EMPTY_PASSWORD: 1
    volumes:
      - "sail-mysql:/var/lib/mysql"
    networks:
      - sail
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-p${DB_PASSWORD}"]
      retries: 3
      timeout: 5s
  redis:
    image: "redis:alpine"
    ports:
      - "${FORWARD_REDIS_PORT:-6379}:6379"
    volumes:
      - "sail-redis:/data"
    networks:
      - sail
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      retries: 3
      timeout: 5s
  meilisearch:
    image: "getmeili/meilisearch:latest"
    ports:
      - "${FORWARD_MEILISEARCH_PORT:-7700}:7700"
    volumes:
      - "sail-meilisearch:/data.ms"
    networks:
      - sail
    healthcheck:
      test:
        [
          "CMD",
          "wget",
          "--no-verbose",
          "--spider",
          "http://localhost:7700/health",
        ]
      retries: 3
      timeout: 5s
  mailhog:
    image: "mailhog/mailhog:latest"
    ports:
      - "${FORWARD_MAILHOG_PORT:-1025}:1025"
      - "${FORWARD_MAILHOG_DASHBOARD_PORT:-8025}:8025"
    networks:
      - sail
  selenium:
    image: "selenium/standalone-chrome"
    volumes:
      - "/dev/shm:/dev/shm"
    networks:
      - sail
networks:
  sail:
    driver: bridge
volumes:
  sail-mysql:
    driver: local
  sail-redis:
    driver: local
  sail-meilisearch:
    driver: local
```

- Build image

## check folder conf/supervisor and delete program with name larave-... if u dont wanna use it

```bash
docker build -t my-webserver .
```

## Otomatisasi CVE (scan, riwayat, auto update)

Tiga workflow di `.github/workflows/`:

| Workflow | Jadwal | Fungsi |
|---|---|---|
| `security-scan.yml` | tiap Senin 02:00 UTC + setiap push ke `main` | Scan `ferilagi/webserver:latest` dan `phpX.Y.Z` dengan Trivy, catat riwayat, render laporan, upload SARIF |
| `security-auto-update.yml` | tiap Senin 03:30 UTC | Cek rilis patch PHP / Node / Alpine di Docker Hub, update `Dockerfile` + build script, buka PR |
| `security-rebuild.yml` | tiap Minggu 04:00 UTC | Kalau ada CVE HIGH/CRITICAL yang sudah dipatch upstream, rebuild + push ulang tag yang sama |

Semua temuan tercatat di satu file yang mudah dibaca: **[CVE-History.md](CVE-History.md)**.

- Bagian **Status terakhir** — ringkasan CVE per image, versi PHP/Node vs upstream, daftar paket yang terdampak (paket + versi terpasang di image), dan daftar CVE CRITICAL/HIGH dengan paket terdampak serta versi perbaikannya. Angka CVE dihitung **unik**: satu CVE dihitung sekali walau menimpa beberapa subpaket dari sumber yang sama (mis. `nginx` + `nginx-mod-*`), dan hanya paket yang benar-benar terpasang di image yang dilaporkan.
- Bagian **Riwayat scan** — satu entri per scan (terbaru di atas, maksimal 60 entri — sekitar setahun ke belakang) berisi jumlah CVE dan CVE baru / CVE yang hilang dibanding scan sebelumnya.
- Tab **Security → Code scanning** — daftar CVE per paket (kalau repo support SARIF).
- Artifact `cve-reports-<run>` — JSON/SARIF mentah Trivy (disimpan 30 hari, tidak di-commit).

Jalankan manual dari laptop (butuh `jq` + `trivy` atau `docker`):

```bash
# scan image yang sudah publish di Docker Hub
bash scripts/security/cve-scan.sh

# scan image lokal
bash scripts/security/cve-scan.sh my-webserver:test

# cek versi upstream & update file tanpa commit
DRY_RUN=1 bash scripts/security/update-base-images.sh
```

### Alur update image

1. `security-auto-update.yml` buka PR "chore(security): update base image php ... / node ...".
2. Review + merge. Lalu rebuild dengan urutan: tag tanpa node dulu, baru tag dengan node
   (karena `Dockerfile` memakai `FROM ferilagi/webserver:phpX.Y.Z`).

   ```bash
   git tag php8.4.28 && git push origin php8.4.28
   git tag php8.4.28_node26.13.1 && git push origin php8.4.28_node26.13.1
   ```

3. `security-scan.yml` jalan otomatis, riwayat CVE image baru tercatat dan bisa dibandingkan
   di [CVE-History.md](CVE-History.md).

Kalau hanya butuh patch nginx/apk (tanpa ganti versi PHP/Node), `security-rebuild.yml` yang
menangani: dia rebuild tag yang sekarang dan push ulang, jadi patch Alpine ikut masuk.

### Yang perlu disiapkan

- Secret `DOCKERHUB_TOKEN` dan variable `DOCKERHUB_USERNAME` (sudah dipakai workflow build).
- Workflow scan butuh izin `contents: write` untuk commit `CVE-History.md`. Kalau branch `main`
  diproteksi, izinkan `github-actions[bot]` push (atau lewat Ruleset bypass), kalau tidak
  commit riwayat akan gagal (laporan tetap tersimpan sebagai artifact).
- Matikan rebuild otomatis kapan saja dengan repository variable `AUTO_REBUILD=false`.

### Batasan yang perlu diketahui

Trivy membaca **paket distro** (apk): nginx, modul nginx, musl, openssl, curl, imagemagick,
dan library lain — ini yang biasanya jadi sumber CVE. PHP core, ekstensi PHP (hasil compile
source / PECL), dan binary Node.js tidak terdeteksi sebagai paket, jadi CVE-nya tidak muncul
di laporan Trivy; untuk itu yang dipakai adalah pemantauan rilis upstream
(`security-auto-update.yml`) — setiap patch PHP/Node baru = perbaikan keamanan yang perlu
di-rebuild.
