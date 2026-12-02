#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source .env; set +a

wp() { docker compose run --rm -T wpcli wp "$@"; }

docker compose up -d --wait wordpress

if ! wp core is-installed; then
    wp core install --url="$WP_URL" --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASS" \
    --admin_email="$WP_ADMIN_EMAIL" --skip-email
fi

wp language core install es_ES --activate
wp option update timezone_string 'Europe/Madrid'
wp rewrite structure '/%postname%/'
wp option update comment_moderation 1
wp option update users_can_register 0
wp theme activate twentytwentyfive
wp plugin delete akismet hello
wp term create category Recetas --slug=recetas