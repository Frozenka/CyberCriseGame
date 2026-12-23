#!/bin/bash
set -e

# =========================================================
# CyberCriseGame (CCG) - Installation Script
# Requires: Debian/Ubuntu, nginx, php-fpm 8.x, certbot (for SSL)
# =========================================================

CYAN='\033[0;36m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

die() { echo -e "${RED}$1${NC}"; exit 1; }

echo -e "${CYAN}=== CyberCriseGame (CCG) - Installation ===${NC}"
echo ""

[ "$EUID" -eq 0 ] || die "Please run as root (sudo ./install.sh)"
command -v nginx > /dev/null || die "nginx is not installed (apt install nginx)"

read -rp "Enter your domain name (e.g. exercises.example.com): " DOMAIN
[[ "$DOMAIN" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])$ ]] || die "Invalid domain name"

read -rsp "Choose a password for the admin panel: " ADMIN_PASS
echo ""
[ -n "$ADMIN_PASS" ] || die "Password is required"

PHP_SOCK=$(find /run/php/ -name "php*-fpm.sock" 2>/dev/null | head -1)
read -rp "PHP-FPM socket [$PHP_SOCK]: " INPUT_SOCK
PHP_SOCK="${INPUT_SOCK:-$PHP_SOCK}"
[ -S "$PHP_SOCK" ] || die "PHP-FPM socket not found (apt install php-fpm)"

read -rp "Set up SSL with Let's Encrypt? (y/n) [y]: " SETUP_SSL
SETUP_SSL="${SETUP_SSL:-y}"
if [ "$SETUP_SSL" = "y" ]; then
  command -v certbot > /dev/null || die "certbot is not installed (apt install certbot)"
  read -rp "Email for Let's Encrypt: " LE_EMAIL
  [ -n "$LE_EMAIL" ] || die "Email is required for Let's Encrypt"
fi

if ! command -v htpasswd > /dev/null; then
  apt-get install -y apache2-utils > /dev/null || die "Could not install apache2-utils (needed for htpasswd)"
fi

# Kept outside /var/www/html, which the default nginx site serves publicly
BASE_DIR="/var/www/ccg"
ACME_DIR="/var/www/ccg-acme"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo -e "${CYAN}Installing to ${BASE_DIR}...${NC}"

mkdir -p "$ACME_DIR" "$BASE_DIR"/{admin,router,config} "$BASE_DIR"/scenarios/{ransomware,darkweb,reverseshell,adfailure}

cp "$SRC_DIR/index.html"  "$BASE_DIR/scenarios/ransomware/index.html"
cp "$SRC_DIR/cyber1.html" "$BASE_DIR/scenarios/darkweb/index.html"
cp "$SRC_DIR/cyber2.html" "$BASE_DIR/scenarios/reverseshell/index.html"
cp "$SRC_DIR/cyber3.html" "$BASE_DIR/scenarios/adfailure/index.html"
cp "$SRC_DIR/admin.html"  "$BASE_DIR/admin/index.html"
cp "$SRC_DIR/save.php"    "$BASE_DIR/admin/save.php"
cp "$SRC_DIR/router.php"  "$BASE_DIR/router/index.php"
sed "s|^\$BASE_DIR = .*|\$BASE_DIR = '$BASE_DIR';|" "$SRC_DIR/paths.php" > "$BASE_DIR/admin/paths.local.php"
cp "$BASE_DIR/admin/paths.local.php" "$BASE_DIR/router/paths.local.php"

# First install only: replace the public example codes with random ones
if [ ! -f "$BASE_DIR/config/config.json" ]; then
  cp "$SRC_DIR/config.example.json" "$BASE_DIR/config/config.json"
  for CODE in abc1 def2 ghi3 jkl4 rnd1; do
    NEW=$(LC_ALL=C tr -dc 'a-hjkmnp-z2-9' < /dev/urandom | head -c 5)
    sed -i "s|\"$CODE\"|\"$NEW\"|" "$BASE_DIR/config/config.json"
  done
fi

# PHP can read everything but only write the config
chown -R root:www-data "$BASE_DIR"
find "$BASE_DIR" -type d -exec chmod 750 {} +
find "$BASE_DIR" -type f -exec chmod 640 {} +
chown -R www-data:www-data "$BASE_DIR/config"

printf '%s' "$ADMIN_PASS" | htpasswd -ciB /etc/nginx/.ccg_htpasswd admin
chown root:www-data /etc/nginx/.ccg_htpasswd
chmod 640 /etc/nginx/.ccg_htpasswd

HEADERS='add_header X-Robots-Tag "noindex, nofollow, nosnippet, noarchive" always;
    add_header Cache-Control "no-store, no-cache, must-revalidate" always;
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;'

ACME="location ^~ /.well-known/acme-challenge/ { auth_basic off; root $ACME_DIR; }"

ADMIN_BODY="root $BASE_DIR/admin;
    index index.html;
    $HEADERS

    auth_basic \"Access Restricted\";
    auth_basic_user_file /etc/nginx/.ccg_htpasswd;
    limit_req zone=ccg burst=50 nodelay;

    location = /api/config {
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $BASE_DIR/admin/save.php;
        fastcgi_pass unix:$PHP_SOCK;
    }
    location ~ \.php\$ { return 404; }
    location / { try_files \$uri \$uri/ =404; }"

ROUTER_BODY="root $BASE_DIR/router;
    $HEADERS
    limit_req zone=ccg burst=50 nodelay;

    location / {
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $BASE_DIR/router/index.php;
        fastcgi_pass unix:$PHP_SOCK;
    }"

# write_site <http|https> <host> <body>
write_site() {
  if [ "$1" = "http" ]; then
    cat <<NGEOF
server {
    listen 80;
    server_name $2;
    $ACME
    $3
}
NGEOF
  else
    cat <<NGEOF
server {
    listen 80;
    server_name $2;
    $ACME
    location / { return 301 https://\$host\$request_uri; }
}
server {
    listen 443 ssl;
    server_name $2;
    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    $3
}
NGEOF
  fi
}

write_sites() {
  {
    # Slows down guessing of the short URL codes and of the admin password
    echo "limit_req_zone \$binary_remote_addr zone=ccg:10m rate=2r/s;"
    echo "limit_req_status 429;"
    write_site "$1" "$DOMAIN" "$ROUTER_BODY"
    write_site "$1" "admin.$DOMAIN" "$ADMIN_BODY"
  } > /etc/nginx/sites-available/ccg
  ln -sf /etc/nginx/sites-available/ccg /etc/nginx/sites-enabled/ccg
  nginx -t
  systemctl reload nginx
}

SCHEME="http"
CERT_FAILED=""
if [ "$SETUP_SSL" = "y" ] && [ -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
  SCHEME="https"
fi
write_sites "$SCHEME"

if [ "$SETUP_SSL" = "y" ] && [ "$SCHEME" = "http" ]; then
  echo -e "${CYAN}Requesting the SSL certificate...${NC}"
  if certbot certonly --webroot -w "$ACME_DIR" --cert-name "$DOMAIN" -d "$DOMAIN" -d "admin.$DOMAIN" \
      --non-interactive --agree-tos -m "$LE_EMAIL" --deploy-hook "systemctl reload nginx"; then
    SCHEME="https"
    write_sites https
  else
    CERT_FAILED=1
  fi
fi

sed -i -e "s|const DOMAIN='example.com';|const DOMAIN='$DOMAIN';|" \
       -e "s|const BASE='https://'|const BASE='$SCHEME://'|" "$BASE_DIR/admin/index.html"

echo ""
echo -e "${GREEN}=== Installation complete ===${NC}"
echo ""
echo -e "Admin panel:  ${CYAN}$SCHEME://admin.$DOMAIN/${NC}"
echo -e "  Login:      ${CYAN}admin${NC} (with the password you just set)"
echo -e "Scenarios:    ${CYAN}$SCHEME://$DOMAIN/<code>${NC}"
echo -e "  The URL codes are listed in the admin panel."
echo ""
echo -e "Press ${CYAN}Ctrl+Shift+Q${NC} to exit fullscreen during an exercise."

if [ -n "$CERT_FAILED" ]; then
  echo ""
  echo -e "${RED}The SSL certificate could not be obtained. Check that $DOMAIN and admin.$DOMAIN point to this server, then run this script again.${NC}"
fi
if [ "$SCHEME" = "http" ]; then
  echo ""
  echo -e "${RED}Warning: without HTTPS the admin password travels in clear text, and browsers disable the keyboard lock (Escape will exit fullscreen).${NC}"
fi
