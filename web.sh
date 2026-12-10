#!/bin/bash

apt-get update
apt-get install -y nginx

cat > /var/www/html/index.html <<'EOF'
<h1>Azure Banking System</h1>
<p>Three-Tier Banking Architecture</p>
EOF

cat > /etc/nginx/sites-available/default <<'EOF'
server {
    listen 80;
    root /var/www/html;

    location /api/ {
        proxy_pass http://10.20.3.10:8080/;
    }
}
EOF

systemctl enable nginx
systemctl restart nginx