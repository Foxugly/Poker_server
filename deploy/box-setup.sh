#!/usr/bin/env bash
#
# Poker_server - server preparation, ONCE, as root (safe to re-run).
# The site has its own Unix user, without sudo (OPERATIONS.md §3.31):
#   /srv/poker/Poker_server  code and venv, poker:poker 750 - unreadable for the other sites
# nginx (www-data) only reads the other folders below.
set -euo pipefail
umask 027
ROOT=/srv/poker
APP=$ROOT/Poker_server
id poker >/dev/null 2>&1 || useradd --system --user-group --home-dir "$ROOT" --no-create-home --shell /usr/sbin/nologin poker
install -d -m 755 -o root -g root "$ROOT"
install -d -m 750 -o poker -g poker "$APP"
install -d -m 2750 -o poker -g www-data "$ROOT/static"
install -d -m 2750 -o poker -g www-data "$ROOT/media"
install -d -m 2750 -o poker -g www-data "$ROOT/www"
[ -d "$APP/.git" ] || sudo -u poker bash -c "umask 027; git clone --quiet https://github.com/Foxugly/Poker_server.git $APP"
if [ ! -x "$APP/.venv/bin/python" ]; then
  sudo -u poker bash -c "umask 027; cd $APP && /usr/bin/python3.14 -m venv .venv \
    && .venv/bin/pip install --quiet --no-cache-dir --require-hashes --no-deps -r requirements.txt && .venv/bin/pip check"
fi
echo "[box-setup] $(id poker) ; $ROOT ready"
