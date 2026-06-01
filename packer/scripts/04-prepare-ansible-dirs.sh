#!/usr/bin/env bash
set -eux

mkdir -p /home/vagrant/.ansible/tmp
chown -R vagrant:vagrant /home/vagrant
chmod 755 /home/vagrant
chmod 700 /home/vagrant/.ansible
chmod 700 /home/vagrant/.ansible/tmp
