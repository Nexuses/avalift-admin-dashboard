#!/bin/bash

echo "[START] Copying built files to Apache root..."

SOURCE_DIR="/var/www/adminpanel/dist"
DEST_DIR="/var/www/dist"
APP_DIR="/var/www/adminpanel"

if [ -d "$SOURCE_DIR" ] && [ "$(ls -A "$SOURCE_DIR")" ]; then
  echo "[START] Found built dist folder, copying..."
  sudo mkdir -p "$DEST_DIR"
  # Clear old assets so stale hashed files don't linger
  sudo find "$DEST_DIR" -mindepth 1 -delete
  sudo cp -a "$SOURCE_DIR"/. "$DEST_DIR"/

  # Ensure SPA .htaccess is present (Vite public/ + repo root fallback)
  if [ -f "$SOURCE_DIR/.htaccess" ]; then
    echo "[START] Using dist/.htaccess"
    sudo cp "$SOURCE_DIR/.htaccess" "$DEST_DIR/.htaccess"
  elif [ -f "$APP_DIR/.htaccess" ]; then
    echo "[START] Copying repo .htaccess to Apache root..."
    sudo cp "$APP_DIR/.htaccess" "$DEST_DIR/.htaccess"
  elif [ -f "$APP_DIR/public/.htaccess" ]; then
    echo "[START] Copying public/.htaccess to Apache root..."
    sudo cp "$APP_DIR/public/.htaccess" "$DEST_DIR/.htaccess"
  else
    echo "[START] WARNING: No .htaccess found — writing minimal SPA fallback"
    sudo tee "$DEST_DIR/.htaccess" > /dev/null <<'EOF'
RewriteEngine On
RewriteBase /
RewriteRule ^index\.html$ - [L]
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule . /index.html [L]
FallbackResource /index.html
EOF
  fi

  sudo chown -R ubuntu:ubuntu "$DEST_DIR"
  echo "[START] Copy complete."
else
  echo "[ERROR] No built files found in $SOURCE_DIR"
  ls -al "$SOURCE_DIR" || true
  exit 1
fi

echo "[START] Enabling Apache SPA routing (mod_rewrite + Directory AllowOverride)..."
sudo a2enmod rewrite headers 2>/dev/null || true

# Install vhost/directory conf so routes work even when .htaccess is ignored
if [ -f "$APP_DIR/scripts/avalift-admin-spa.conf" ]; then
  sudo cp "$APP_DIR/scripts/avalift-admin-spa.conf" /etc/apache2/conf-available/avalift-admin-spa.conf
  sudo a2enconf avalift-admin-spa 2>/dev/null || true
fi

echo "[START] Restarting Apache..."
sudo systemctl restart apache2

echo "[START] Verifying SPA fallback..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1/login || true)
echo "[START] Local /login status: ${HTTP_CODE}"

echo "[START] Done."
