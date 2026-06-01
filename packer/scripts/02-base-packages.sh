#!/usr/bin/env bash
set -eux

DEBIAN_FRONTEND=noninteractive apt-get install -y \
  curl \
  wget \
  ca-certificates \
  gnupg \
  lsb-release \
  software-properties-common \
  python3 \
  python3-pip \
  python3-venv \
  openssh-server \
  net-tools \
  vim \
  tar \
  gzip \
  unzip
