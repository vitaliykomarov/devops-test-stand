#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKER_DIR="${PROJECT_ROOT}/packer"
VAGRANT_DIR="${PROJECT_ROOT}/vagrant"

USE_DEFAULTS=false
RUN_PACKER=true
RUN_BOX_ADD=true
RUN_VAGRANT=true

DEFAULT_BOX_NAME="devops-test-stand-ubuntu24-k3s"
DEFAULT_VM_NAME="devops-test-stand-ubuntu24-k3s"
DEFAULT_ISO_URL="https://mirror.yandex.ru/ubuntu-releases/24.04/ubuntu-24.04.3-live-server-amd64.iso"
DEFAULT_ISO_CHECKSUM="none"

DEFAULT_SSH_USERNAME="vagrant"
DEFAULT_SSH_PASSWORD="vagrant"

DEFAULT_MASTER_IP="192.168.56.10"
DEFAULT_WORKER_IP="192.168.56.11"

DEFAULT_VM_MEMORY="4096"
DEFAULT_VM_CPUS="2"
DEFAULT_VM_DISK_SIZE="20480"

DEFAULT_K3S_VERSION="v1.35.1+k3s1"

usage() {
  cat <<EOF
Usage: ./setup.sh [options]

Options:
  --defaults        Use default values without interactive prompts
  --skip-packer     Do not run packer init/validate/build
  --skip-box-add    Do not add the generated box to Vagrant
  --skip-vagrant    Do not run vagrant up
  -h, --help        Show this help message

Examples:
  ./setup.sh
  ./setup.sh --defaults
  ./setup.sh --defaults --skip-vagrant
  ./setup.sh --skip-packer --skip-box-add
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --defaults)
      USE_DEFAULTS=true
      shift
      ;;
    --skip-packer)
      RUN_PACKER=false
      shift
      ;;
    --skip-box-add)
      RUN_BOX_ADD=false
      shift
      ;;
    --skip-vagrant)
      RUN_VAGRANT=false
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      echo
      usage
      exit 1
      ;;
  esac
done

ask() {
  local prompt="$1"
  local default_value="$2"
  local result

  if [[ "${USE_DEFAULTS}" == "true" ]]; then
    printf '%s' "${default_value}"
    return
  fi

  read -r -p "${prompt} [${default_value}]: " result
  if [[ -z "${result}" ]]; then
    result="${default_value}"
  fi
  printf '%s' "${result}"
}

BOX_NAME="$(ask "Box name" "${DEFAULT_BOX_NAME}")"
VM_NAME="$(ask "Builder VM name" "${DEFAULT_VM_NAME}")"
ISO_URL="$(ask "Ubuntu ISO URL" "${DEFAULT_ISO_URL}")"
ISO_CHECKSUM="$(ask "ISO checksum (or none)" "${DEFAULT_ISO_CHECKSUM}")"

SSH_USERNAME="$(ask "SSH username" "${DEFAULT_SSH_USERNAME}")"
SSH_PASSWORD="$(ask "SSH password" "${DEFAULT_SSH_PASSWORD}")"

MASTER_IP="$(ask "Master node IP" "${DEFAULT_MASTER_IP}")"
WORKER_IP="$(ask "Worker node IP" "${DEFAULT_WORKER_IP}")"

VM_MEMORY="$(ask "VM memory (MB)" "${DEFAULT_VM_MEMORY}")"
VM_CPUS="$(ask "VM vCPUs" "${DEFAULT_VM_CPUS}")"
VM_DISK_SIZE="$(ask "VM disk size (MB)" "${DEFAULT_VM_DISK_SIZE}")"

K3S_VERSION="$(ask "k3s version" "${DEFAULT_K3S_VERSION}")"

BOX_FILE="${BOX_NAME}.box"

echo
echo "==> Writing local configuration files"

cat > "${PACKER_DIR}/variables.auto.pkrvars.hcl" <<EOF
box_name     = "${BOX_NAME}"
vm_name      = "${VM_NAME}"
iso_url      = "${ISO_URL}"
iso_checksum = "${ISO_CHECKSUM}"

ssh_username = "${SSH_USERNAME}"
ssh_password = "${SSH_PASSWORD}"

vm_memory    = ${VM_MEMORY}
vm_cpus      = ${VM_CPUS}
vm_disk_size = ${VM_DISK_SIZE}
EOF

cat > "${VAGRANT_DIR}/config.yml" <<EOF
box_name: "${BOX_NAME}"
ssh_username: "${SSH_USERNAME}"
ssh_password: "${SSH_PASSWORD}"
master_ip: "${MASTER_IP}"
worker_ip: "${WORKER_IP}"
vm_memory: ${VM_MEMORY}
vm_cpus: ${VM_CPUS}
EOF

cat > "${PACKER_DIR}/files/k3s/VERSION.txt" <<EOF
k3s version: ${K3S_VERSION}
architecture: amd64
install mode: airgap
EOF

echo "Created: ${PACKER_DIR}/variables.auto.pkrvars.hcl"
echo "Created: ${VAGRANT_DIR}/config.yml"
echo "Updated: ${PACKER_DIR}/files/k3s/VERSION.txt"

if [[ "${RUN_PACKER}" == "true" ]]; then
  echo
  echo "==> Running Packer build"
  cd "${PACKER_DIR}"
  packer init .
  packer validate .
  packer build .
else
  echo
  echo "==> Skipping Packer build"
fi

if [[ "${RUN_BOX_ADD}" == "true" ]]; then
  echo
  echo "==> Adding box to Vagrant"
  cd "${PACKER_DIR}"
  vagrant box remove "${BOX_NAME}" -f || true
  vagrant box add "${BOX_NAME}" "./${BOX_FILE}"
else
  echo
  echo "==> Skipping Vagrant box add"
fi

if [[ "${RUN_VAGRANT}" == "true" ]]; then
  echo
  echo "==> Starting Vagrant stand"
  cd "${VAGRANT_DIR}"
  mkdir -p shared
  vagrant destroy -f || true
  vagrant up
else
  echo
  echo "==> Skipping Vagrant up"
fi

echo
echo "Done."
echo "Box name: ${BOX_NAME}"