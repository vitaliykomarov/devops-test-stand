# DevOps Test Stand

Локальный Kubernetes-стенд, подготовленный с использованием Packer, Vagrant, Ansible и k3s.

[English version](README.md)

Данный проект предназначен для автоматизированной подготовки локального тестового стенда на базе **Ubuntu 24.04**, **Packer**, **Vagrant**, **Oracle VirtualBox**, **Ansible** и **k3s**.

## Назначение

Проект используется для создания воспроизводимого локального Kubernetes-стенда, предназначенного для тестирования и проверки изменений.

Стенд состоит из двух виртуальных машин:

- **master** — управляющий узел **k3s server**
- **worker** — рабочий узел **k3s agent**

## Архитектура решения

Решение разделено на три основных этапа:

- **Packer** — сборка базового box-образа
- **Vagrant** — развертывание виртуальных машин на основе подготовленного box
- **Ansible (ansible_local)** — автоматическая настройка узлов внутри виртуальных машин

## Структура проекта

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

## Требования

Перед началом работы должны быть установлены:
* **Oracle VirtualBox**
* **Vagrant**
* **Packer**

## Необходимые артефакты k3s

В каталог `packer/files/k3s/` необходимо поместить следующие файлы:
* `VERSION.txt`
* `install.sh`
* `k3s`
* `k3s-airgap-images-amd64.tar.zst`

## Быстрый запуск

1. Загрузить артефакты k3s:
```bash
./download-k3s-assets.sh
```

2. Запустите скрипт настройки:
```bash
./setup.sh
```

Скрипт выполнит следующие действия:
* запросит необходимые параметры
* использует значения по умолчанию, если ничего не введено
* создаст локальные конфигурационные файлы
* при необходимости запустит Packer
* при необходимости добавит собранный box в Vagrant
* при необходимости запустит развертывание стенда

## Скрипт настройки

В проект включён интерактивный скрипт настройки:
```bash
./setup.sh
```
Доступные флаги:
* `--defaults` — использовать значения по умолчанию без запросов
* `--skip-packer` — не запускать сборку Packer
* `--skip-box-add` — не добавлять box в Vagrant
* `--skip-vagrant` — не выполнять vagrant up
* `--help` — показать справку

Примеры:
```bash
./setup.sh --defaults
./setup.sh --defaults --skip-vagrant
./setup.sh --skip-packer --skip-box-add
```

## Создаваемые локальные файлы

Скрипт создаёт:
* `packer/variables.auto.pkrvars.hcl`
* `vagrant/config.yml`

Эти файлы предназначены для локального использования и не должны попадать в Git.

## Ручной порядок работы

### 1. Сборка box-образа

```bash
cd packer
packer init .
packer validate .
packer build .
```

### 2. Добавление box в Vagrant
```bash
vagrant box remove <box_name> -f
vagrant box add <box_name> ./<box_name>.box
```

### 3. Запуск стенда
```bash
cd ../vagrant
mkdir -p shared
vagrant destroy -f
vagrant up
```

### 4. Проверка кластера
```bash
vagrant ssh master -c "cd /vagrant && ansible-playbook playbooks/verify.yml"
```

### Ожидаемый результат

После завершения развертывания и проверки кластер должен содержать две ноды:
* **master**
* **worker**

Обе ноды должны находиться в состоянии **Ready**.

## Примечания
* **Packer** подготавливает переиспользуемый базовый образ
* **Vagrant** разворачивает виртуальные машины
* **Ansible** настраивает узлы внутри виртуальных машин
* **k3s** устанавливается из заранее подготовленных локальных артефактов

## Удаление стенда

Для удаления стенда выполните:
```bash
vagrant destroy -f
```

## Возможные направления развития

В качестве дальнейшего развития решения можно рассматривать:
* централизованное хранение box-образов
* интеграцию с внутренним хранилищем артефактов
* автоматическую раздачу обновлённых образов
* расширенные сценарии проверки
* интеграцию с внутренними инструментами разработки