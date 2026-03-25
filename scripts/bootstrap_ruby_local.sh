#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="${ROOT_DIR}/prototype/ruby"

cd "${APP_DIR}"

echo "[1/4] Checking/installing gems"
./bin/bundle check || ./bin/bundle install

echo "[2/4] Creating database"
./bin/rails db:create

echo "[3/4] Running migrations"
./bin/rails db:migrate

echo "[4/4] Seeding data"
./bin/rails db:seed

echo "Bootstrap complete. Start server with:"
echo "  cd ${APP_DIR} && ./bin/dev -b 127.0.0.1 -p 3000"
