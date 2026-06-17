#!/bin/bash
# Cria evidência forense com exclusão sequencial (preserva recuperação via icat)
set -euo pipefail

EVID_DIR="/home/kali/evidencias"
DISK_IMG="$EVID_DIR/disco_teste/pendrive_bruto.img"
MNT="/mnt/forense_usb"
ORIG="$EVID_DIR/logs/conteudo_original"

sudo umount -l "$MNT" 2>/dev/null || true
sudo losetup -D 2>/dev/null || true
mkdir -p "$ORIG"

truncate -s 512M "$DISK_IMG"
LOOP=$(sudo losetup -f)
sudo losetup -P "$LOOP" "$DISK_IMG"
echo "$LOOP" > "$EVID_DIR/logs/loop_device.txt"

sudo parted -s "$LOOP" mklabel msdos mkpart primary fat32 1MiB 100%
sleep 1
sudo mkfs.vfat -F 32 -n EVIDENCIA "${LOOP}p1"
sudo mkdir -p "$MNT"
sudo mount "${LOOP}p1" "$MNT"

w() { echo -e "$2" | sudo tee "$1" > /dev/null; }

w "$MNT/notas_reuniao.txt" "REUNIÃO CONFIDENCIAL - PROJETO ALPHA
Data: 16/06/2025
Participantes: João Silva, Maria Costa, Carlos Mendes"

w "$MNT/relatorio_confidencial.pdf" "%PDF-1.4
RELATÓRIO CONFIDENCIAL - PROJETO ALPHA
Empresa: TechCorp Solutions | Autor: João Silva
CLASSIFICAÇÃO: RESTRITO"

w "$MNT/lista_clientes.docx" "LISTA DE CLIENTES - CONFIDENCIAL
1. Banco Nacional S.A.
2. Indústria Metalúrgica Ltda
3. Hospital Central
Exportado por: João Silva em 16/06/2025"

w "$MNT/credenciais_sistema.txt" "=== CREDENCIAIS SISTEMA INTERNO ===
Servidor: srv-dados.techcorp.local
Usuario: joao.silva
Senha: Alpha2025!Secure
Token API: sk_live_8f3d9a1b6d4c2e7f"

sudo cp /usr/share/pixmaps/debian-logo.png "$MNT/captura_tela.png"
sudo cp /usr/share/pixmaps/debian-logo.png "$MNT/foto_documento.jpg"

cd "$MNT" && sudo zip -q backup_dados.zip lista_clientes.docx credenciais_sistema.txt relatorio_confidencial.pdf
cd - > /dev/null

sudo touch -t 202506160810 "$MNT/notas_reuniao.txt"
sudo touch -t 202506160815 "$MNT/relatorio_confidencial.pdf"
sudo touch -t 202506160820 "$MNT/lista_clientes.docx"
sudo touch -t 202506160825 "$MNT/credenciais_sistema.txt"
sudo touch -t 202506160830 "$MNT/foto_documento.jpg"
sudo touch -t 202506160832 "$MNT/captura_tela.png"
sudo touch -t 202506160835 "$MNT/backup_dados.zip"

# Backup conteúdo original para validação
sudo cp -a "$MNT"/* "$ORIG/" 2>/dev/null || true
sudo cp "$MNT/backup_dados.zip" "$ORIG/" 2>/dev/null || true

# Exclusão sequencial com sync (últimos deletados = melhor recuperação)
sudo rm -f "$MNT/relatorio_confidencial.pdf" && sync
sudo rm -f "$MNT/lista_clientes.docx" && sync
sudo rm -f "$MNT/foto_documento.jpg" && sync
sudo rm -f "$MNT/captura_tela.png" && sync
sudo rm -f "$MNT/credenciais_sistema.txt" && sync
sudo rm -f "$MNT/backup_dados.zip" && sync

sudo umount -l "$MNT"
sudo dd if="$LOOP" of="$EVID_DIR/evidencia.img" bs=4M status=none conv=fsync
sudo losetup -d "$LOOP"
sha256sum "$EVID_DIR/evidencia.img" | tee "$EVID_DIR/logs/evidencia.sha256"
echo "Evidência final gerada."
