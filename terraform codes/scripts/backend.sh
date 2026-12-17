#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y docker.io
systemctl enable --now docker
docker run -d --restart always --name backend -p 80:80 nginx:alpine sh -c 'echo "<h1>Backend Docker: $(hostname)</h1>" > /usr/share/nginx/html/index.html; exec nginx -g "daemon off;"'
