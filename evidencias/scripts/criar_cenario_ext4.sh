#!/bin/bash
set -euo pipefail

EVID_DIR="/home/kali/evidencias"
DISK_IMG="$EVID_DIR/disco_teste/pendrive_bruto.img"
MNT="/mnt/forense_usb"

sudo umount -l "$MNT" 2>/dev/null || true
LOOP_OLD=$(losetup -j "$DISK_IMG" 2>/dev/null | cut -d: -f1 || true)
[ -n "$LOOP_OLD" ] && sudo losetup -d "$LOOP_OLD" 2>/dev/null || true

truncate -s 512M "$DISK_IMG"
LOOP=$(sudo losetup -f)
sudo losetup -P "$LOOP" "$DISK_IMG"
echo "$LOOP" > "$EVID_DIR/logs/loop_device.txt"

sudo parted -s "$LOOP" mklabel msdos mkpart primary ext4 1MiB 100%
sleep 1
sudo mkfs.ext4 -F -L EVIDENCIA "${LOOP}p1"
sudo mkdir -p "$MNT"
sudo mount "${LOOP}p1" "$MNT"

write_file() {
  echo -e "$2" | sudo tee "$1" > /dev/null
}

write_file "$MNT/notas_reuniao.txt" "REUNIÃO CONFIDENCIAL - PROJETO ALPHA
Data: 16/06/2025
Participantes: João Silva, Maria Costa, Carlos Mendes"

write_file "$MNT/relatorio_confidencial.pdf" "%PDF-1.4
RELATÓRIO CONFIDENCIAL - PROJETO ALPHA
TechCorp Solutions - João Silva - RESTRITO"

write_file "$MNT/lista_clientes.docx" "LISTA DE CLIENTES - CONFIDENCIAL
1. Banco Nacional S.A.
2. Indústria Metalúrgica Ltda
Exportado: João Silva 16/06/2025"

write_file "$MNT/credenciais_sistema.txt" "CREDENCIAIS SISTEMA INTERNO
srv-dados.techcorp.local | joao.silva | Alpha2025!Secure"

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

sudo rm -f "$MNT/relatorio_confidencial.pdf" "$MNT/lista_clientes.docx" \
  "$MNT/credenciais_sistema.txt" "$MNT/foto_documento.jpg" \
  "$MNT/captura_tela.png" "$MNT/backup_dados.zip"

sync
sudo umount -l "$MNT"
echo "Cenário ext4 criado em $DISK_IMG via $LOOP"
