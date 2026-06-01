#!/usr/bin/env bash
set -eux

DEBIAN_FRONTEND=noninteractive apt-get install -y ansible

ansible --version
