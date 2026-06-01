packer {
  required_plugins {
    virtualbox = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/virtualbox"
    }
    vagrant = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

variable "box_name" {
  type    = string
  default = "devops-test-stand-ubuntu24-k3s"
}

variable "vm_name" {
  type    = string
  default = "devops-test-stand-ubuntu24-k3s"
}

variable "iso_url" {
  type    = string
  default = "https://mirror.yandex.ru/ubuntu-releases/24.04/ubuntu-24.04.3-live-server-amd64.iso"
}

variable "iso_checksum" {
  type    = string
  default = "none"
}

variable "ssh_username" {
  type    = string
  default = "vagrant"
}

variable "ssh_password" {
  type    = string
  default = "vagrant"
}

variable "vm_memory" {
  type    = number
  default = 4096
}

variable "vm_cpus" {
  type    = number
  default = 2
}

variable "vm_disk_size" {
  type    = number
  default = 20480
}

source "virtualbox-iso" "ubuntu24" {
  vm_name              = var.vm_name
  guest_os_type        = "Ubuntu_64"
  iso_url              = var.iso_url
  iso_checksum         = var.iso_checksum

  ssh_username         = var.ssh_username
  ssh_password         = var.ssh_password
  ssh_timeout          = "45m"
  shutdown_command     = "echo '${var.ssh_password}' | sudo -S shutdown -P now"

  cpus                 = var.vm_cpus
  memory               = var.vm_memory
  disk_size            = var.vm_disk_size
  hard_drive_interface = "sata"
  guest_additions_mode = "disable"
  headless             = true

  http_directory = "http"

  boot_wait = "5s"

  boot_command = [
    "c<wait>",
    "linux /casper/vmlinuz autoinstall ds=nocloud-net\\;s=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ ---<enter><wait>",
    "initrd /casper/initrd<enter><wait>",
    "boot<enter>"
  ]
}

build {
  name    = "${var.box_name}-build"
  sources = ["source.virtualbox-iso.ubuntu24"]

  provisioner "file" {
    source      = "files/k3s"
    destination = "/tmp/"
  }

  provisioner "shell" {
    execute_command = "echo '${var.ssh_password}' | {{ .Vars }} sudo -S -E bash '{{ .Path }}'"
    scripts = [
      "scripts/01-update.sh",
      "scripts/02-base-packages.sh",
      "scripts/03-install-ansible.sh",
      "scripts/04-prepare-ansible-dirs.sh",
      "scripts/05-copy-k3s-assets.sh",
      "scripts/06-cleanup.sh"
    ]
  }

  post-processor "vagrant" {
    output = "${var.box_name}.box"
  }
}
