#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# iniciar-vm.sh — Sobe uma VM Ubuntu 24.04 local via Multipass com cloud-init
# Uso: ./iniciar-vm.sh [nome-da-vm] [cpus] [memoria] [disco]
# Exemplo: ./iniciar-vm.sh opencode-dev 4 6G 30G
# ==============================================================================

VM_NAME="${1:-opencode-dev}"
CPUS="${2:-4}"
MEMORY="${3:-6G}"
DISK="${4:-30G}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/../cloud-init/user-data.yaml" ]]; then
  USER_DATA="$SCRIPT_DIR/../cloud-init/user-data.yaml"
else
  USER_DATA="$SCRIPT_DIR/user-data.yaml"
fi

if ! command -v multipass >/dev/null 2>&1; then
  echo "[ERRO] Multipass não encontrado."
  echo "       Instale no Ubuntu com: sudo snap install multipass"
  exit 1
fi

if [[ ! -f "$USER_DATA" ]]; then
  echo "[ERRO] Arquivo user-data.yaml não encontrado em: $USER_DATA"
  exit 1
fi

if multipass info "$VM_NAME" >/dev/null 2>&1; then
  echo "[INFO] A VM '$VM_NAME' já existe."
  multipass info "$VM_NAME"
  exit 0
fi

echo "[INFO] Criando VM '$VM_NAME' (Ubuntu 24.04 LTS | ${CPUS} vCPU | ${MEMORY} RAM | ${DISK} Disco)..."
echo "[INFO] Isso pode levar alguns minutos na primeira execução (download da imagem + instalação de pacotes)."

multipass launch 24.04   --name "$VM_NAME"   --cpus "$CPUS"   --memory "$MEMORY"   --disk "$DISK"   --cloud-init "$USER_DATA"

echo ""
echo "[OK] VM '$VM_NAME' criada e provisionada!"
multipass info "$VM_NAME"

VM_IP="$(multipass info "$VM_NAME" --format csv | awk -F, 'NR==2 {print $3}')"
echo ""
echo "=================================================================="
echo " Próximos passos:"
echo "  • Terminal (Multipass): multipass shell $VM_NAME"
echo "  • SSH direto:           ssh dev@${VM_IP}"
echo "  • Desktop gráfico RDP:  conecte em ${VM_IP}:3389 (usuário: dev)"
echo "  • Alterar senha padrão: multipass exec $VM_NAME -- sudo passwd dev"
echo "=================================================================="
