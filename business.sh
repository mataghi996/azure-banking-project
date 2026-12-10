#!/bin/bash
export SQL_SERVER="${sql_endpoint}"
export SQL_DATABASE="${sql_database}"

mkdir -p /opt/banking

cat > /opt/banking/app.py <<'EOF'
from http.server import BaseHTTPRequestHandler, HTTPServer
import json

class BankingAPI(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()

        response = {
            "message": "Welcome to Azure Banking API",
            "status": "Running"
        }

        self.wfile.write(json.dumps(response).encode())

HTTPServer(("0.0.0.0", 8080), BankingAPI).serve_forever()
EOF

cat > /etc/systemd/system/banking.service <<'EOF'
[Unit]
Description=Banking API
After=network.target

[Service]
ExecStart=/usr/bin/python3 /opt/banking/app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable banking
systemctl start banking