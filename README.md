# Magento 2.4.6-p14 Upgrade Training Environment

This workspace is a small Magento Open Source `2.4.6-p14` environment with one custom module:

- Module: `Training_UpgradeDemo`
- Test URL: `http://localhost:8081/upgrade-demo/`

The goal is to have a clean base for practicing how to upgrade a customized Magento project from `2.4.6-p14` to `2.4.6-p15`.

## Prerequisites

- Docker and Docker Compose
- Magento Composer credentials for `repo.magento.com`

This project expects the Magento Composer auth file at:

```bash
/home/duchuy/.config/composer/auth.json
```

If your auth file is somewhere else, copy `.env.example` to `.env` and change `COMPOSER_AUTH_FILE`.

## Install

Run:

```bash
cp .env.example .env
./scripts/dev-install.sh
```

The script will:

1. Build a PHP 8.2 FPM image with Magento-required extensions.
2. Start MySQL 8 and OpenSearch 2.12.
3. Run `composer install` for Magento `2.4.6-p14`.
4. Run `bin/magento setup:install`.
5. Enable `Training_UpgradeDemo`.
6. Start the web container on `http://localhost:8081/`.

## Verify

Check Magento version:

```bash
docker compose run --rm app php bin/magento --version
```

Check the custom module:

```bash
docker compose run --rm app php bin/magento module:status Training_UpgradeDemo
curl -L http://localhost:8081/upgrade-demo/
```

Expected custom module response:

```text
Training_UpgradeDemo is enabled on Magento 2.4.6-p14.
```

## Useful Commands

Start services:

```bash
docker compose up -d
```

Run Magento CLI:

```bash
docker compose run --rm app php bin/magento cache:flush
```

Open a shell in the PHP container:

```bash
docker compose run --rm app bash
```

Stop services:

```bash
docker compose down
```

Reset the local database and OpenSearch data:

```bash
docker compose down -v
```

## Upgrade Practice Notes

For the actual training task, this environment gives you:

- A known Magento base version in `composer.json`: `2.4.6-p14`
- A local custom module under `app/code/Training/UpgradeDemo`
- A frontend URL to verify custom behavior before and after upgrade

A typical upgrade exercise from `2.4.6-p14` to `2.4.6-p15` would include:

1. Create a branch and record the current working baseline.
2. Verify current Magento version and custom module behavior.
3. Change Magento package constraints from `2.4.6-p14` to `2.4.6-p15`.
4. Run `composer update magento/product-community-edition --with-dependencies`.
5. Review changed dependencies and generated `composer.lock`.
6. Run `bin/magento setup:upgrade`.
7. Run DI compile, static content deploy if needed, cache flush, and regression checks.
8. Re-test the custom module URL.
