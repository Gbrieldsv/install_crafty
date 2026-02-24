#!/bin/bash

# ==========================================
# INSTALAÇÃO PROFISSIONAL CRAFTY CONTROLLER 4
# ==========================================

set -e

echo "🚀 Iniciando instalação profissional do Crafty 4..."

# Verifica root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Execute como root: sudo bash install_crafty_pro.sh"
  exit 1
fi

echo "📦 Atualizando sistema..."
apt update -y && apt upgrade -y

echo "📦 Instalando dependências..."
apt install -y curl git ufw

echo "⬇️ Baixando instalador..."
cd /opt
rm -rf crafty-installer-4.0
git clone https://gitlab.com/crafty-controller/crafty-installer-4.0.git
cd crafty-installer-4.0

chmod +x install_crafty.sh
./install_crafty.sh

echo "⏳ Aguardando estrutura..."
sleep 10

# ==========================
# Criando serviço systemd
# ==========================

echo "⚙️ Criando serviço systemd..."

cat <<EOF > /etc/systemd/system/crafty.service
[Unit]
Description=Crafty Controller 4
After=network.target

[Service]
Type=simple
User=crafty
WorkingDirectory=/var/opt/minecraft/crafty
ExecStart=/var/opt/minecraft/crafty/run_crafty.sh
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable crafty
systemctl start crafty

# ==========================
# Firewall
# ==========================

echo "🔥 Configurando firewall..."

ufw allow 8443/tcp
ufw allow 8000/tcp
ufw --force enable

# ==========================
# Informações finais
# ==========================

IP=$(hostname -I | awk '{print $1}')

echo ""
echo "==========================================="
echo "✅ INSTALAÇÃO FINALIZADA COM SUCESSO!"
echo "==========================================="
echo ""
echo "🌐 Acesse no navegador:"
echo "https://$IP:8443"
echo ""
echo "🔑 Credenciais padrão:"
cat /var/opt/minecraft/crafty/crafty-4/app/config/default-creds.txt
echo ""
echo "📊 Status do serviço:"
systemctl status crafty --no-pager
echo ""