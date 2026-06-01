#!/usr/bin/env bash
set -eux

rm -rf /tmp/k3s
apt-get autoremove -y
apt-get clean
rm -rf /var/lib/apt/lists/*
