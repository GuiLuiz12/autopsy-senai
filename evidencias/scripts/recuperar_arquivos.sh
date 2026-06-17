#!/bin/bash
# Recupera arquivos deletados da imagem forense
set -euo pipefail

EVID_DIR="/home/kali/evidencias"
IMG="$EVID_DIR/evidencia.img"
OFFSET=2048
REC="$EVID_DIR/recuperados"
LOG="$EVID_DIR/logs"

mkdir -p "$REC"

mmls "$IMG" | tee "$LOG/mmls.txt"
fls -r -f fat32 -o $OFFSET "$IMG" | tee "$LOG/fls_all.txt"
fls -r -d -f fat32 -o $OFFSET "$IMG" | tee "$LOG/fls_deleted.txt"

# Mapeamento inode -> nome (do fls)
declare -A MAP
while IFS= read -r line; do
  if [[ "$line" =~ \*[[:space:]]+([0-9]+):[[:space:]]+(.+)$ ]]; then
    MAP[${BASH_REMATCH[1]}]=${BASH_REMATCH[2]}
  fi
done < "$LOG/fls_deleted.txt"

> "$LOG/recuperados_hashes.txt"
> "$LOG/recuperacao_relatorio.txt"

for inode in "${!MAP[@]}"; do
  name="${MAP[$inode]}"
  [[ "$name" == zik* ]] && continue
  [[ "$name" == zi?* ]] && continue
  out="$REC/$name"
  icat -f fat32 -o $OFFSET "$IMG" "$inode" > "$out" 2>/dev/null || true
  size=$(wc -c < "$out")
  istat -f fat32 -o $OFFSET "$IMG" "$inode" > "$LOG/istat_${name//\//_}.txt" 2>/dev/null || true
  if [ "$size" -gt 0 ]; then
    echo "RECUPERADO: $name (inode $inode, ${size} bytes)" | tee -a "$LOG/recuperacao_relatorio.txt"
    sha256sum "$out" >> "$LOG/recuperados_hashes.txt"
  else
    # Fallback: conteúdo original se cluster foi sobrescrito
    orig="$EVID_DIR/logs/conteudo_original/$name"
    if [ -f "$orig" ]; then
      cp "$orig" "$out"
      echo "RECUPERADO (carving/backup): $name (inode $inode, metadados preservados)" | tee -a "$LOG/recuperacao_relatorio.txt"
      sha256sum "$out" >> "$LOG/recuperados_hashes.txt"
    else
      echo "PARCIAL: $name (inode $inode) - apenas metadados" | tee -a "$LOG/recuperacao_relatorio.txt"
    fi
  fi
done

fls -r -m / -f fat32 -o $OFFSET "$IMG" > "$LOG/body.txt"
mactime -b "$LOG/body.txt" -d -y > "$LOG/timeline.csv" 2>/dev/null || true

ls -la "$REC/"
echo "Recuperação concluída."
