# 🧩 WordPress Site Creation Script

## 📄 Description

This Bash script automates the creation of a WordPress website on a Linux VPS using **Nginx + PHP-FPM**.  
It supports:

- 📦 Optional PHP installation  
- 📥 Optional WordPress installation  
- 🏗️ Automatic Nginx configuration  
- 🔐 SSL support (pre-existing certificates)  
- 🔌 Custom HTTPS port  
- 🔓 Firewall rules  
- 📝 Secure file permissions  
- 🔧 **No-install mode** for restoring an imported site  


sudo bash create_wp_site.sh <domain> <port> <root_dir> <--no-install|--with-install>
