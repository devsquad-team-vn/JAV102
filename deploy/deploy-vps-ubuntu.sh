#!/usr/bin/env bash
# Script tu dong cai dat & trien khai PolyCoffee (Servlet/JSP + WebSocket + Tomcat + Nginx + SQL Server) tren VPS Ubuntu 20.04/22.04 LTS
# @author Khoa (Nhóm PolyCoffee - JAV102)
set -e

echo "=== 1. Cap nhat he thong & cai dat Java JDK 21 ==="
sudo apt update
sudo apt install -y openjdk-21-jdk curl wget unzip nginx
java -version

echo "=== 2. Cai dat Apache Tomcat 10.1 (Jakarta EE 10 / Servlet 6.0 / WebSocket 2.1) ==="
TOMCAT_VER="10.1.34"
if [ ! -d /opt/tomcat ]; then
    cd /opt
    sudo wget -q "https://downloads.apache.org/tomcat/tomcat-10/v${TOMCAT_VER}/bin/apache-tomcat-${TOMCAT_VER}.tar.gz"
    sudo tar -xzf "apache-tomcat-${TOMCAT_VER}.tar.gz"
    sudo mv "apache-tomcat-${TOMCAT_VER}" tomcat
    sudo rm -f "apache-tomcat-${TOMCAT_VER}.tar.gz"
    sudo chmod +x /opt/tomcat/bin/*.sh
fi

echo "=== 3. Tao thu muc luu anh upload & cau hinh bien moi truong cho Tomcat (setenv.sh) ==="
sudo mkdir -p /var/polycoffee_images
sudo chmod 755 /var/polycoffee_images

cat <<'EOF' | sudo tee /opt/tomcat/bin/setenv.sh > /dev/null
export CATALINA_OPTS="$CATALINA_OPTS -Xms256m -Xmx512m"
# Bo comment va dien thong tin thuc te tren VPS (tuyet doi khong hard-code vao WAR/Git):
# export POLYCOFFEE_DB_URL="jdbc:sqlserver://localhost:1433;databaseName=polycoffee;encrypt=true;trustServerCertificate=true;"
# export POLYCOFFEE_DB_USER="sa"
# export POLYCOFFEE_DB_PASSWORD="<MAT_KHAU_MANH_SQL_SERVER>"
# export POLYCOFFEE_SMTP_USER="<EMAIL_GMAIL_APP>"
# export POLYCOFFEE_SMTP_PASS="<APP_PASSWORD_16_KY_TU>"
# export POLYCOFFEE_SEPAY_TOKEN="<SEPAY_API_TOKEN>"
# export SEPAY_BANK_CODE="<MA_NGAN_HANG>"
# export SEPAY_ACCOUNT_NUMBER="<SO_TAI_KHOAN>"
export UPLOAD_DIR="/var/polycoffee_images"
EOF
sudo chmod +x /opt/tomcat/bin/setenv.sh

echo "=== 4. Deploy file CODEJAV102.war len Tomcat ==="
if [ -f "./CODEJAV102.war" ]; then
    sudo cp ./CODEJAV102.war /opt/tomcat/webapps/CODEJAV102.war
    /opt/tomcat/bin/shutdown.sh || true
    sleep 2
    /opt/tomcat/bin/startup.sh
else
    echo "[LUU Y] Hay build CODEJAV102.war va copy vao /opt/tomcat/webapps/CODEJAV102.war"
fi

echo "=== 5. Cau hinh Nginx Reverse Proxy (HTTP + WebSocket) & Firewall (Chan cong 8080 ngoai Internet) ==="
if [ -f "./deploy/nginx-polycoffee.conf" ]; then
    sudo cp ./deploy/nginx-polycoffee.conf /etc/nginx/sites-available/polycoffee
    sudo ln -sf /etc/nginx/sites-available/polycoffee /etc/nginx/sites-enabled/polycoffee
    sudo rm -f /etc/nginx/sites-enabled/default
    sudo nginx -t
    sudo systemctl reload nginx
fi

sudo ufw allow 22/tcp || true
sudo ufw allow 80/tcp || true
sudo ufw allow 443/tcp || true
sudo ufw deny 8080/tcp || true

echo "=== HOAN TAT TRIEN KHAI! Kiem tra qua: http://<IP_VPS>/health ==="
