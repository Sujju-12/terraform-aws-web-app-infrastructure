#!/bin/bash
set -euxo pipefail

apt-get update
apt-get install -y apache2

cat <<'EOF' > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
  <title>Terraform AWS Web Project</title>
</head>
<body>
  <h1>Terraform AWS Web Project - Server 1</h1>
  <p>This page is served by an EC2 instance provisioned with Terraform.</p>
</body>
</html>
EOF

systemctl enable --now apache2
