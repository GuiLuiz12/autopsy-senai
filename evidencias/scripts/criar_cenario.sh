#!/bin/bash
set -euo pipefail

EVID_DIR="/home/kali/evidencias"
DISK_IMG="$EVID_DIR/disco_teste/pendrive_bruto.img"
MNT="/mnt/forense_usb"

truncate -s 512M "$DISK_IMG"

LOOP=$(sudo losetup -f)
sudo losetup -P "$LOOP" "$DISK_IMG"
echo "$LOOP" > "$EVID_DIR/logs/loop_device.txt"

sudo parted -s "$LOOP" mklabel msdos mkpart primary fat32 1MiB 100%
sleep 1
sudo mkfs.vfat -F 32 -n EVIDENCIA "${LOOP}p1"

sudo mkdir -p "$MNT"
sudo mount "${LOOP}p1" "$MNT"

# Cenário: colaborador João Silva - Projeto Alpha
sudo tee "$MNT/notas_reuniao.txt" > /dev/null <<'EOF'
REUNIÃO CONFIDENCIAL - PROJETO ALPHA
Data: 16/06/2025
Participantes: João Silva, Maria Costa, Carlos Mendes

Pontos discutidos:
- Lista de clientes corporativos (anexo)
- Credenciais de acesso ao sistema interno
- Plano de migração de dados sensíveis
EOF

sudo tee "$MNT/relatorio_confidencial.pdf" > /dev/null <<'EOF'
%PDF-1.4
RELATÓRIO CONFIDENCIAL - PROJETO ALPHA
Empresa: TechCorp Solutions
Autor: João Silva
Conteúdo: Dados financeiros Q2/2025, projeções de receita e lista de contratos VIP.
CLASSIFICAÇÃO: RESTRITO
EOF

sudo tee "$MNT/lista_clientes.docx" > /dev/null <<'EOF'
LISTA DE CLIENTES - CONFIDENCIAL
1. Banco Nacional S.A. - CNPJ 00.000.000/0001-00
2. Indústria Metalúrgica Ltda - CNPJ 11.111.111/0001-11
3. Hospital Central - CNPJ 22.222.222/0001-22
4. Governo Estadual - Contrato #2025-ALPHA-001
Exportado por: João Silva em 16/06/2025
EOF

sudo tee "$MNT/credenciais_sistema.txt" > /dev/null <<'EOF'
=== CREDENCIAIS SISTEMA INTERNO ===
Servidor: srv-dados.techcorp.local
Usuario: joao.silva
Senha: Alpha2025!Secure
Banco de dados: db_clientes_prod
Token API: sk_live_8f3d9a1b6d4c2e7f
EOF

sudo cp /usr/share/pixmaps/debian-logo.png "$MNT/captura_tela.png" 2>/dev/null || \
  sudo cp /usr/share/icons/Adwaita/16x16/devices/drive-removable-media.png "$MNT/captura_tela.png"

sudo cp /usr/share/pixmaps/debian-logo.png "$MNT/foto_documento.jpg" 2>/dev/null || \
  sudo cp /usr/share/icons/Adwaita/16x16/devices/drive-removable-media.png "$MNT/foto_documento.jpg"

cd "$MNT"
sudo zip -q backup_dados.zip lista_clientes.docx credenciais_sistema.txt relatorio_confidencial.pdf

# Timeline simulada com timestamps controlados
sudo touch -t 202506160810 "$MNT/notas_reuniao.txt"
sudo touch -t 202506160815 "$MNT/relatorio_confidencial.pdf"
sudo touch -t 202506160820 "$MNT/lista_clientes.docx"
sudo touch -t 202506160825 "$MNT/credenciais_sistema.txt"
sudo touch -t 202506160830 "$MNT/foto_documento.jpg"
sudo touch -t 202506160832 "$MNT/captura_tela.png"
sudo touch -t 202506160835 "$MNT/backup_dados.zip"

# Modificação adicional
sudo touch -t 202506160820 "$MNT/lista_clientes.docx"

# Simular exclusão de evidências (08:35-08:40)
sudo rm -f "$MNT/relatorio_confidencial.pdf"
sudo rm -f "$MNT/lista_clientes.docx"
sudo rm -f "$MNT/credenciais_sistema.txt"
sudo rm -f "$MNT/foto_documento.jpg"
sudo rm -f "$MNT/captura_tela.png"
sudo rm -f "$MNT/backup_dados.zip"

sync
sudo umount "$MNT"

echo "Cenário criado com sucesso em $DISK_IMG"
echo "Arquivos ativos restantes: notas_reuniao.txt"
ls -la "$EVID_DIR/disco_teste/"
