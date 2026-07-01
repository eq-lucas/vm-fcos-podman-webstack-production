#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

VM_NAME="${VM_NAME:-fcos-podman-lab}"
OVA_PATH="${OVA_PATH:-}"
IGNITION_HOST_IP="${IGNITION_HOST_IP:-192.168.56.1}"
IGNITION_PORT="${IGNITION_PORT:-8000}"
HOSTONLY_ADAPTER="${HOSTONLY_ADAPTER:-vboxnet0}"
IGNITION_URL="http://${IGNITION_HOST_IP}:${IGNITION_PORT}/config.ign"

if ! command -v butane >/dev/null 2>&1; then
    echo "Erro: o comando 'butane' nao foi encontrado. Instale o Butane antes de executar."
    exit 1
fi

if ! command -v VBoxManage >/dev/null 2>&1; then
    echo "Erro: o comando 'VBoxManage' nao foi encontrado. Instale o VirtualBox antes de executar."
    exit 1
fi

if [ -z "$OVA_PATH" ]; then
    echo "Erro: defina o caminho da OVA do Fedora CoreOS na variavel OVA_PATH."
    echo "Exemplo: OVA_PATH=~/Downloads/fedora-coreos-virtualbox.x86_64.ova ./rodar.sh"
    exit 1
fi

if [ ! -f "$OVA_PATH" ]; then
    echo "Erro: arquivo OVA nao encontrado: $OVA_PATH"
    exit 1
fi

if [ ! -f "config.bu" ]; then
    echo "Erro: arquivo config.bu nao encontrado."
    exit 1
fi

cat > pointer.bu <<EOF_POINTER
variant: fcos
version: 1.5.0
ignition:
  config:
    merge:
      - source: ${IGNITION_URL}
EOF_POINTER

echo "Gerando arquivos Ignition..."
butane --pretty --strict config.bu > config.ign
butane --pretty --strict pointer.bu > pointer.ign

pkill -f "python3 -m http.server ${IGNITION_PORT}" 2>/dev/null || true
pkill -f "python -m http.server ${IGNITION_PORT}" 2>/dev/null || true
sleep 1

echo "Servindo config.ign em ${IGNITION_URL} ..."
python3 -m http.server "$IGNITION_PORT" --bind 0.0.0.0 >/tmp/fcos-podman-lab-http.log 2>&1 &
HTTP_PID=$!
sleep 2

curl -fsS "http://127.0.0.1:${IGNITION_PORT}/config.ign" >/dev/null

if VBoxManage list vms | grep -q "\"${VM_NAME}\""; then
    echo "Removendo VM anterior: ${VM_NAME}"
    VBoxManage controlvm "$VM_NAME" poweroff 2>/dev/null || true
    sleep 3
    VBoxManage unregistervm "$VM_NAME" --delete
fi

echo "Importando OVA do Fedora CoreOS..."
VBoxManage import "$OVA_PATH" --vsys 0 --vmname "$VM_NAME"
VBoxManage modifyvm "$VM_NAME" --nic1 nat
VBoxManage modifyvm "$VM_NAME" --nic2 hostonly --hostonlyadapter2 "$HOSTONLY_ADAPTER"
VBoxManage guestproperty set "$VM_NAME" "/Ignition/Config" "$(cat pointer.ign)"

VBoxManage startvm "$VM_NAME"

echo ""
echo "VM iniciada: ${VM_NAME}"
echo "Ignition remoto: ${IGNITION_URL}"
echo "Servidor HTTP local em execucao com PID: ${HTTP_PID}"
echo "Quando a VM terminar o primeiro boot, acesse a aplicacao pelo IP da VM na porta 80."
echo "Para encerrar o servidor local depois do boot: kill ${HTTP_PID}"
