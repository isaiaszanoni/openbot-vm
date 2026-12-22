#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# gerar-seed.sh — Valida cloud-init e gera seed.iso (provedor NoCloud)
# Uso: ./gerar-seed.sh
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR"
if [[ -f "$SCRIPT_DIR/../cloud-init/user-data.yaml" ]]; then
  ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
  USER_DATA="$ROOT_DIR/cloud-init/user-data.yaml"
  META_DATA="$ROOT_DIR/cloud-init/meta-data.yaml"
else
  USER_DATA="$ROOT_DIR/user-data.yaml"
  META_DATA="$ROOT_DIR/meta-data.yaml"
fi

OUT_ISO="$ROOT_DIR/seed.iso"

if [[ ! -f "$USER_DATA" || ! -f "$META_DATA" ]]; then
  echo "[ERRO] Arquivos user-data.yaml e/ou meta-data.yaml não encontrados."
  exit 1
fi

if grep -q "SUBSTITUA_PELA_SUA_CHAVE_PUBLICA_AQUI" "$USER_DATA"; then
  echo "[AVISO] Você ainda não substituiu o placeholder de chave SSH em: $USER_DATA"
  echo "        Dica: rode 'cat ~/.ssh/id_ed25519.pub' e cole no campo ssh_authorized_keys."
fi

# 1. Validação opcional do schema com cloud-init (se instalado no host)
if command -v cloud-init >/dev/null 2>&1; then
  echo "[INFO] Validando schema do user-data.yaml..."
  cloud-init schema --config-file "$USER_DATA"
else
  echo "[INFO] 'cloud-init' não instalado no host — pulando validação de schema."
fi

# 2. Geração da imagem seed.iso com rótulo cidata
if command -v cloud-localds >/dev/null 2>&1; then
  echo "[INFO] Gerando $OUT_ISO usando cloud-localds..."
  cloud-localds "$OUT_ISO" "$USER_DATA" "$META_DATA"
elif command -v genisoimage >/dev/null 2>&1; then
  echo "[INFO] Gerando $OUT_ISO usando genisoimage..."
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  cp "$USER_DATA" "$TMP_DIR/user-data"
  cp "$META_DATA" "$TMP_DIR/meta-data"
  genisoimage -output "$OUT_ISO" -volid cidata -joliet -rock "$TMP_DIR/user-data" "$TMP_DIR/meta-data"
else
  echo "[ERRO] Instale 'cloud-image-utils' (cloud-localds) ou 'genisoimage' para gerar a seed.iso."
  echo "       No Ubuntu/Debian: sudo apt install cloud-image-utils"
  exit 1
fi

echo "[OK] Imagem gerada com sucesso em: $OUT_ISO"
echo "     Anexe esta ISO como drive óptico na VM (VirtualBox ou KVM/libvirt) no primeiro boot."
