#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
K3S_DIR="${PROJECT_ROOT}/packer/files/k3s"
VERSION_FILE="${K3S_DIR}/VERSION.txt"

if [[ ! -f "${VERSION_FILE}" ]]; then
  echo "ERROR: VERSION.txt not found: ${VERSION_FILE}"
  exit 1
fi

# shellcheck disable=SC1090
source "${VERSION_FILE}"

: "${K3S_VERSION:?K3S_VERSION is not set in VERSION.txt}"
: "${K3S_ARCH:=amd64}"

INSTALL_SCRIPT_URL="https://raw.githubusercontent.com/k3s-io/k3s/master/install.sh"
K3S_BINARY_URL="https://github.com/k3s-io/k3s/releases/download/${K3S_VERSION}/k3s"
K3S_AIRGAP_URL="https://github.com/k3s-io/k3s/releases/download/${K3S_VERSION}/k3s-airgap-images-${K3S_ARCH}.tar.zst"

mkdir -p "${K3S_DIR}"

echo "==> Downloading k3s assets"
echo "Version: ${K3S_VERSION}"
echo "Arch: ${K3S_ARCH}"
echo

echo "==> Downloading install.sh from GitHub raw"
wget -O "${K3S_DIR}/install.sh" "${INSTALL_SCRIPT_URL}"

echo "==> Downloading k3s binary"
wget -O "${K3S_DIR}/k3s" "${K3S_BINARY_URL}"

echo "==> Downloading airgap archive"
wget -O "${K3S_DIR}/k3s-airgap-images-${K3S_ARCH}.tar.zst" "${K3S_AIRGAP_URL}"

chmod +x "${K3S_DIR}/install.sh"
chmod +x "${K3S_DIR}/k3s"

echo
echo "Downloaded files:"
ls -lh "${K3S_DIR}"
echo
echo "Done."