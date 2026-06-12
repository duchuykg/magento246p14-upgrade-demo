#!/usr/bin/env bash
set -euo pipefail

if [ ! -f .env ]; then
    cp .env.example .env
fi

set -a
# shellcheck disable=SC1091
. ./.env
set +a

docker compose build app
docker compose up -d db opensearch

docker compose run --rm app composer install

if [ ! -f app/etc/env.php ]; then
    docker compose run --rm app php bin/magento setup:install \
        --base-url="${MAGENTO_BASE_URL:-http://localhost:8081/}" \
        --db-host=db \
        --db-name="${MYSQL_DATABASE:-magento}" \
        --db-user="${MYSQL_USER:-magento}" \
        --db-password="${MYSQL_PASSWORD:-magento}" \
        --backend-frontname="${MAGENTO_BACKEND_FRONTNAME:-admin}" \
        --admin-firstname="${MAGENTO_ADMIN_FIRSTNAME:-Admin}" \
        --admin-lastname="${MAGENTO_ADMIN_LASTNAME:-User}" \
        --admin-email="${MAGENTO_ADMIN_EMAIL:-admin@example.com}" \
        --admin-user="${MAGENTO_ADMIN_USER:-admin}" \
        --admin-password="${MAGENTO_ADMIN_PASSWORD:-Admin123123}" \
        --language=en_US \
        --currency="${MAGENTO_CURRENCY:-USD}" \
        --timezone="${MAGENTO_TIMEZONE:-Asia/Bangkok}" \
        --use-rewrites=1 \
        --search-engine=opensearch \
        --opensearch-host=opensearch \
        --opensearch-port=9200 \
        --opensearch-index-prefix=magento246p14 \
        --opensearch-enable-auth=0
fi

docker compose run --rm app php bin/magento module:enable Training_UpgradeDemo --clear-static-content
docker compose run --rm app php bin/magento setup:upgrade
docker compose run --rm app php bin/magento cache:flush
docker compose up -d app web

echo "Frontend: ${MAGENTO_BASE_URL:-http://localhost:8081/}"
echo "Custom module test URL: ${MAGENTO_BASE_URL:-http://localhost:8081/}upgrade-demo/"
