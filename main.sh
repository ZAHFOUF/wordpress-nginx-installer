#!/bin/bash

DOMAIN=$1
PORT=$2
ROOT_DIR=$3
MODE=$4   # --no-install ou --with-install

if [ -z "$DOMAIN" ] || [ -z "$PORT" ] || [ -z "$ROOT_DIR" ] || [ -z "$MODE" ]; then
    echo "Usage:"
    echo "  sudo bash create_wp_site.sh <domain> <port> <root_dir> <--no-install|--with-install>"
    exit 1
fi

echo "🚀 Configuration du site : $DOMAIN"
echo "🔌 Port : $PORT"
echo "📂 Dossier : $ROOT_DIR"
echo "⚙️ Mode : $MODE"

mkdir -p $ROOT_DIR
chown -R www-data:www-data $ROOT_DIR
chmod -R 755 $ROOT_DIR

#####################################
# 1) INSTALLATION PHP + EXTENSIONS #
#####################################
if [ "$MODE" = "--with-install" ]; then
    echo "📦 Installation des extensions PHP nécessaires..."
    apt update -y
    apt install -y php php-fpm php-mysql php-xml php-mbstring php-curl php-zip php-gd php-intl unzip wget
fi

###############################
# 2) INSTALLATION WORDPRESS   #
###############################
if [ "$MODE" = "--with-install" ]; then
    echo "📥 Téléchargement WordPress..."
    cd /tmp
    wget https://wordpress.org/latest.zip -O wp.zip
    unzip -o wp.zip

    echo "📁 Déploiement WordPress..."
    mv wordpress/* $ROOT_DIR
    chown -R www-data:www-data $ROOT_DIR
fi

###################################
# 3) CRÉATION CONFIG NGINX        #
###################################
NGINX_CONF="/etc/nginx/sites-available/$DOMAIN.conf"

cat > $NGINX_CONF <<EOL
server {
    listen $PORT ssl;
    server_name $DOMAIN;

    root $ROOT_DIR;
    index index.php index.html;

    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    # Fix WordPress sur port custom
    location / {
        try_files \$uri \$uri/ /index.php?\$args;
    }

    location ~ \.php\$ {
        include fastcgi_params;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
    }

    location ~* \.(jpg|jpeg|png|gif|ico|css|js|woff2?|ttf|svg|eot)\$ {
        expires 30d;
        add_header Cache-Control "public, no-transform";
        access_log off;
    }
}

server {
    listen 80;
    server_name $DOMAIN;

    location /.well-known/acme-challenge/ {
        root $ROOT_DIR;
    }

    location / {
        return 301 https://$DOMAIN:$PORT\$request_uri;
    }
}
EOL

ln -sf $NGINX_CONF /etc/nginx/sites-enabled/

###################################
# 4) OUVERTURE DU PORT FIREWALL   #
###################################
echo "🔓 Ouverture du port $PORT..."
ufw allow $PORT/tcp

###################################
# 5) RECHARGER NGINX               #
###################################
echo "🔄 Vérification Nginx..."
nginx -t && systemctl reload nginx

echo ""
echo "🎉 SITE CRÉÉ AVEC SUCCÈS !"
echo "🌍 URL : https://$DOMAIN:$PORT"
echo "📁 Dossier : $ROOT_DIR"
echo "⚙️ Config Nginx : $NGINX_CONF"
echo ""
