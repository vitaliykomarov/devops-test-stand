# DevOps Test Stand

Local Kubernetes test stand built with Packer, Vagrant, Ansible and k3s.

[Русская версия](README.ru.md)

This project automates the preparation of a local test stand based on **Ubuntu 24.04**, **Packer**, **Vagrant**, **Oracle VirtualBox**, **Ansible**, and **k3s**.

## Purpose

The project is intended to create a reproducible local Kubernetes test environment for development and feature validation.

The stand consists of two virtual machines:

- **master** — k3s server node
- **worker** — k3s agent node

## Architecture

The solution is divided into three main stages:

- **Packer** — builds a reusable base box image
- **Vagrant** — deploys virtual machines from the prepared box
- **Ansible (ansible_local)** — configures the nodes inside the guest VMs

## Project structure

```text
devops-test-stand/
├─ README.md
├─ README.ru.md
├─ LICENSE
├─ .gitignore
├─ setup.sh
├─ download-k3s-assets.sh
├─ packer/
│  ├─ ubuntu24.pkr.hcl
│  ├─ http/
│  │  ├─ user-data
│  │  └─ meta-data
│  ├─ files/
│  │  └─ k3s/
│  │     ├─ VERSION.txt
│  │     ├─ install.sh
│  │     ├─ k3s
│  │     └─ k3s-airgap-images-amd64.tar.zst
│  └─ scripts/
│     ├─ 01-update.sh
│     ├─ 02-base-packages.sh
│     ├─ 03-install-ansible.sh
│     ├─ 04-prepare-ansible-dirs.sh
│     ├─ 05-copy-k3s-assets.sh
│     └─ 06-cleanup.sh
└─ vagrant/
   ├─ Vagrantfile
   ├─ playbooks/
   │  ├─ site.yml
   │  ├─ master.yml
   │  ├─ worker.yml
   │  └─ verify.yml
   └─ shared/
```

## Requirements
The following tools must be installed:
* **Oracle VirtualBox**
* **Vagrant**
* **Packer**

## Required k3s artifacts

The following files must be placed into `packer/files/k3s/`:
* `VERSION.txt`
* `install.sh`
* `k3s`
* `k3s-airgap-images-amd64.tar.zst`

## Quick start

1. Download k3s artifacts:

```bash
./download-k3s-assets.sh
```

2. Run the setup script:

```bash
./setup.sh
```

The script will:
* ask for configuration values
* use defaults if nothing is entered
* generate local configuration files
* optionally run Packer
* optionally add the generated box to Vagrant
* optionally start the stand with Vagrant

## Setup script

The project includes an interactive setup script:

```bash
./setup.sh
```

Available flags:
* `--defaults` — use default values without prompts
* `--skip-packer` — skip Packer build
* `--skip-box-add` — skip adding the box to Vagrant
* `--skip-vagrant` — skip vagrant up
* `--help` — show usage information

Examples:
```bash
./setup.sh --defaults
./setup.sh --defaults --skip-vagrant
./setup.sh --skip-packer --skip-box-add
```

## Generated local configuration files

The script creates:
* `packer/variables.auto.pkrvars.hcl`
* `vagrant/config.yml`

These files are intended for local use and should not be committed to Git.

## Manual workflow
### 1. Build the box
```bash
cd packer
packer init .
packer validate .
packer build .
```

### 2. Add the box to Vagrant
```bash
vagrant box remove <box_name> -f
vagrant box add <box_name> ./<box_name>.box
```
### 3. Start the stand
```bash
cd ../vagrant
mkdir -p shared
vagrant destroy -f
vagrant up
```
### 4. Verify the cluster
```bash
vagrant ssh master -c "cd /vagrant && ansible-playbook playbooks/verify.yml"
```

## Expected result

After deployment and verification, the cluster should contain:
* **master**
* **worker**

Both nodes should be in the **Ready** state.

## Notes
* **Packer** prepares the reusable base image
* **Vagrant** deploys the virtual machines
* **Ansible** configures the nodes inside the guest VMs
* **k3s** is installed from preloaded local artifacts

## Cleanup
To remove the stand:
```bash
vagrant destroy -f
```
## Future improvements
Possible future improvements include:
* centralized storage of prepared box images
* internal artifact repository integration
* automatic distribution of updated images
* additional validation scenarios
* integration with internal development tooling
