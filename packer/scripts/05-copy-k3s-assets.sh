#!/usr/bin/env bash
set -eux

mkdir -p /opt/k3s
mkdir -p /var/lib/rancher/k3s/agent/images

cp /tmp/k3s/install.sh /opt/k3s/install.sh
cp /tmp/k3s/k3s /opt/k3s/k3s
cp /tmp/k3s/VERSION.txt /opt/k3s/VERSION.txt

AIRGAP_FILE="$(find /tmp/k3s -maxdepth 1 -type f -name 'k3s-airgap-images-*.tar.zst' | head -n 1)"

if [[ -z "${AIRGAP_FILE}" ]]; then
  echo "ERROR: k3s airgap archive not found in /tmp/k3s"
  exit 1
fi

cp "${AIRGAP_FILE}" /opt/k3s/

chmod +x /opt/k3s/install.sh
chmod +x /opt/k3s/k3s

chown -R root:root /opt/k3s