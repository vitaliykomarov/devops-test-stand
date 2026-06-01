#!/usr/bin/env bash
set -eux

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
