#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx
cat > /var/www/html/index.html <<'PAGINA'
<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>Terraform EP3</title></head>
<body><h1>Sitio estatico - ${environment}</h1><p>Integrantes: ${integrantes}</p></body></html>
PAGINA
systemctl enable --now nginx
