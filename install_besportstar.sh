
chmod +x install_besportstar.sh

chmod +x install_besportstar.sh



#!/bin/bash
# ==========================================================
# Script d’installation automatique pour Ubuntu 24.04
# Environnement de développement web - BESPORTSTAR
# ==========================================================

# --- Variables MySQL (modifiable avant exécution)
DB_NAME="BeSportStar"
DB_USER="stanmania"
DB_PASS="lemuel@03/05/2008@"

# --- Mise à jour du système
echo "==> Mise à jour du système..."
sudo apt update && sudo apt upgrade -y

# --- Installation Apache, MySQL, PHP
echo "==> Installation Apache, MySQL, PHP..."
sudo apt install apache2 mysql-server php libapache2-mod-php php-mysql -y

# --- Installation Git et VS Code
echo "==> Installation de Git..."
sudo apt install git -y

echo "==> Installation de VS Code..."
sudo snap install code --classic

# --- Activation et démarrage des services
echo "==> Activation Apache et MySQL..."
sudo systemctl enable apache2
sudo systemctl start apache2
sudo systemctl enable mysql
sudo systemctl start mysql

# --- Configuration MySQL
echo "==> Configuration MySQL et création base utilisateur..."
sudo mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};"
sudo mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
sudo mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

# --- Création de l’arborescence projet
echo "==> Création des dossiers du projet..."
mkdir -p ~/Projects/BESPORTSTAR/{www,logs,backups,scripts}
sudo ln -s ~/Projects/BESPORTSTAR/www /var/www/besportstar

# --- Configuration Apache pour le projet
echo "==> Configuration du Virtual Host Apache..."
VHOST_CONF="/etc/apache2/sites-available/besportstar.conf"
sudo bash -c "cat > $VHOST_CONF" <<EOL
<VirtualHost *:80>
    ServerAdmin admin@besportstar.com
    ServerName besportstar.local
    DocumentRoot /var/www/besportstar
    ErrorLog \${APACHE_LOG_DIR}/besportstar_error.log
    CustomLog \${APACHE_LOG_DIR}/besportstar_access.log combined
</VirtualHost>
EOL

# Activer le site et recharger Apache
sudo a2ensite besportstar.conf
sudo a2dissite 000-default.conf
sudo systemctl reload apache2

# --- Test PHP
echo "<?php phpinfo(); ?>" > ~/Projects/BESPORTSTAR/www/index.php

# --- Résumé
echo "=========================================================="
echo " Installation terminée avec succès !"
echo " Apache : http://localhost"
echo " Base MySQL : ${DB_NAME}"
echo " Utilisateur MySQL : ${DB_USER}"
echo " Mot de passe : ${DB_PASS}"
echo " Dossier projet : ~/Projects/BESPORTSTAR"
echo "=========================================================="
