# DeploymentIS

Lab assignments for the **Deployment of Information and Communication Systems** course.

Author: Mykhailo Davydenko, group IK-41.

## Labs

| # | Topic | Code | Report | Branch |
|---|---|---|---|---|
| 1 | Creating a virtual machine with Vagrant | [`labs/labvagrant/`](labs/labvagrant/) | [Davydenko_lab_1.docx](reports/Davydenko_lab_1.docx) | [`labs/lab_1`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_1) |
| 2 | Installing Docker and running the first container | — (Docker CLI commands only) | [Davydenko_lab_2.docx](reports/Davydenko_lab_2.docx) | [`labs/lab_2`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_2) |
| 3 | Working with Docker images | [`mydockerapp/`](labs/mydockerapp/), [`myflaskapp/`](labs/myflaskapp/), [`mynodeapp/`](labs/mynodeapp/) | [Davydenko_lab_3.docx](reports/Davydenko_lab_3.docx) | [`labs/lab_3`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_3) |
| 4 | Networking in Docker | [`myflaskapp/`](labs/myflaskapp/) (v3.0 with MySQL) | [Davydenko_lab_4.docx](reports/Davydenko_lab_4.docx) | [`labs/lab_4`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_4) |
| 5 | Docker Compose: multi-container apps (LEMP stack) | [`docker_compose_lab/`](labs/docker_compose_lab/), [`lemp_compose/`](labs/lemp_compose/) | [Davydenko_lab_5.docx](reports/Davydenko_lab_5.docx) | [`labs/lab_5`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_5) |
| 6 | Getting started with Kubernetes using Minikube | [`lab6/`](labs/lab6/) | [Davydenko_lab_6.docx](reports/Davydenko_lab_6.docx) | [`labs/lab_6`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_6) |
| 7 | Deploying a Linux VM in the cloud (Azure) with Terraform | [`lab7/terraform/`](labs/lab7/terraform/) | [Davydenko_lab_7.docx](reports/Davydenko_lab_7.docx) | [`labs/lab_7`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_7) |
| 8 | Configuration management with Ansible (nginx load balancer + 2 Apache servers) | [`lab8/terraform/`](labs/lab8/terraform/), [`lab8/ansible/`](labs/lab8/ansible/) | [Davydenko_lab_8.docx](reports/Davydenko_lab_8.docx) | [`labs/lab_8`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_8) |

Each lab is done in its own `labs/lab_N` branch and merged into `main` via a pull request, so a lab branch shows the code exactly as it was at that lab. Reports are written in Ukrainian.

## Repository structure

```
.
├── labs/
│   ├── labvagrant/          # Lab 1: Vagrantfile for two VMs (Ubuntu 24.04 + Debian 12)
│   ├── mydockerapp/         # Lab 3: static page served by nginx
│   ├── myflaskapp/          # Lab 3–4: Flask app (Python), connects to MySQL since v3.0
│   ├── mynodeapp/           # Lab 3: Express app (Node.js)
│   ├── docker_compose_lab/  # Lab 5: nginx + PHP-FPM via Compose
│   ├── lemp_compose/        # Lab 5: LEMP stack (nginx, PHP-FPM, MySQL, phpMyAdmin)
│   ├── lab6/                # Lab 6: Flask app for Kubernetes + Ingress manifest
│   ├── lab7/terraform/      # Lab 7: one Ubuntu VM on Azure, Docker + nginx via cloud-init
│   └── lab8/
│       ├── terraform/       # Lab 8: three Ubuntu VMs on Azure (lb01, app01, app02)
│       └── ansible/         # Lab 8: inventory, ansible.cfg, playbooks, nginx template
└── reports/                 # Lab reports (.docx)
```

## Environment

- macOS on Apple Silicon (arm64)
- Vagrant 2.4.9 + UTM hypervisor (`vagrant_utm` plugin 0.1.6)
- Docker Desktop 4.95.0 for labs 1–5 (Docker Engine 29.8.2, Docker Compose v5.6.0), 4.101.0 for lab 6 (Docker Engine 29.10.1)
- Minikube v1.39.0 (docker driver, Kubernetes v1.37.0, containerd), kubectl v1.36.1
- Terraform 1.17.3 (from `hashicorp/tap`), azurerm provider 4.81.0, Azure CLI 2.94.0
- Ansible 15.1.0 (ansible-core 2.22.1) from Homebrew
- Azure for Students subscription, region Poland Central

Docker images are built for `linux/arm64`. All Docker commands below assume Docker Desktop is running and are run from the repository root unless stated otherwise.

## Running

### Lab 1 — Vagrant

```bash
vagrant plugin install vagrant_utm   # once
cd labs/labvagrant
vagrant up                           # VMs: ubuntu (2 CPU, 2 GB RAM) and debian (1 CPU, 1 GB RAM)
vagrant status
vagrant ssh ubuntu
vagrant destroy -f
```

### Lab 3 — Docker images

```bash
# nginx — static page → http://localhost:8080
docker build -t my-nginx:1.0 labs/mydockerapp
docker run -d -p 8080:80 my-nginx:1.0

# Node.js (Express) → http://localhost:4000 and http://localhost:4000/about
docker build -t mynodeapp:2.0 labs/mynodeapp
docker run -d -p 4000:4000 mynodeapp:2.0
```

- **Node.js:** the port comes from the `PORT` environment variable (`ENV PORT=4000` in the Dockerfile). It can be overridden without rebuilding:
  `docker run -d -p 5050:5050 -e PORT=5050 mynodeapp:2.0`
- **Flask:** the Lab 3 version (2.0) is on the [`labs/lab_3`](https://github.com/MykhailoDav/DeploymentIS/tree/labs/lab_3) branch; `main` holds v3.0 from Lab 4.

### Lab 4 — Networking in Docker

The Flask app (v3.0) connects to MySQL by the container name `db`, which Docker's built-in DNS resolves inside a user-defined network.

```bash
docker network create myapp-net
docker run -d --name db --network=myapp-net -e MYSQL_ROOT_PASSWORD=1234 mysql:8
docker build -t myflaskapp:3.0 labs/myflaskapp
docker run -d --name flaskapp --network=myapp-net -p 5000:5000 myflaskapp:3.0

# wait ~30 s for MySQL to start, then open http://localhost:5000/db
docker exec -it flaskapp ping -c 4 db
```

- The database has no published port, so it is reachable only from containers in `myapp-net`.
- `werkzeug==2.2.3` is pinned because Flask 2.2 is incompatible with Werkzeug 3.x; `cryptography` is required by PyMySQL for MySQL 8 authentication.
- `iputils-ping` is installed in the image because `python:*-slim` does not include `ping`.
- On macOS, port 5000 may be taken by AirPlay Receiver. If so, use `-p 5001:5000`.

Clean up: `docker rm -f flaskapp db && docker network rm myapp-net`.

### Lab 5 — Docker Compose

**nginx + PHP-FPM** → http://localhost:8080 (`phpinfo()` page)

```bash
cd labs/docker_compose_lab
docker compose up -d
docker compose down
```

**LEMP stack** → app at http://localhost:8080, phpMyAdmin at http://localhost:8081 (login `webuser` / `webpass`)

```bash
cd labs/lemp_compose
docker compose up -d --build
docker compose logs -f db            # wait for "ready for connections ... port: 3306", then Ctrl+C
docker compose down                  # keeps the database volume; add -v to delete the data too
```

- The PHP service is built from [`php/Dockerfile`](labs/lemp_compose/php/Dockerfile), which adds the `mysqli` extension missing from the official `php:8.2-fpm` image.
- The obsolete top-level `version:` key is omitted; current Compose ignores it and prints a warning.
- `depends_on` only waits for the MySQL container to start, not for the database to be ready, so the page shows a connection error for the first 10–30 s after the first start.

To stop containers started with `docker run`: `docker ps`, then `docker stop <container_id>`.

### Lab 6 — Kubernetes with Minikube

The Flask app in [`lab6/flask-app/`](labs/lab6/flask-app/) is the final v2: it prints its version, the pod name and an optional `APP_MESSAGE` from the environment.

```bash
brew install minikube                # kubectl is installed as a dependency
minikube start --driver=docker

docker build -t flask-k8s-app:v2 labs/lab6/flask-app
minikube image load flask-k8s-app:v2
kubectl create deployment flask-app --image=flask-k8s-app:v2
kubectl scale deployment flask-app --replicas=3
kubectl expose deployment flask-app --type=NodePort --port=5000
minikube service flask-app --url     # on macOS opens a tunnel; keep this terminal open

# configuration from a ConfigMap
kubectl create configmap flask-config --from-literal=APP_MESSAGE="Hello from ConfigMap"
kubectl set env deployment/flask-app --from=configmap/flask-config

# Ingress: flask.local → flask-app, nginx.local → web-deploy
kubectl create deployment web-deploy --image=nginx
kubectl expose deployment web-deploy --type=NodePort --port=80
minikube addons enable ingress
kubectl apply -f labs/lab6/ingress.yaml
minikube tunnel                      # separate terminal; asks for the admin password (ports 80/443)
curl -H "Host: flask.local" http://127.0.0.1
curl -H "Host: nginx.local" http://127.0.0.1
```

- Use an explicit image tag. With `latest`, Kubernetes sets `imagePullPolicy: Always`, tries Docker Hub and the pod ends in `ErrImagePull`.
- `eval $(minikube docker-env)` does not work here: the cluster runs containerd, so images are passed with `minikube image load`.
- Resource usage: `minikube addons enable metrics-server`, then `kubectl top pods` after about a minute.

Stop the cluster with `minikube stop` (state is kept) or remove it with `minikube delete`.

### Lab 7 — Linux VM on Azure with Terraform

The first part (a VM created in the Azure portal, Docker and nginx installed over SSH) has no code and is described in the report. The Terraform part creates a resource group, VNet, subnet, static public IP, NSG (ports 22 and 80), NIC and an Ubuntu 24.04 VM; cloud-init installs `docker.io` and starts an nginx container serving `/opt/web/index.html`.

```bash
brew install azure-cli hashicorp/tap/terraform
az login
ssh-keygen -t ed25519 -f ~/.ssh/azure_lab7 -C "lab7-azure"

cd labs/lab7/terraform
export TF_VAR_subscription_id=$(az account show --query id -o tsv)
terraform init
terraform plan                       # 8 to add
terraform apply
eval "$(terraform output -raw ssh_command)"    # on the VM: cloud-init status --wait; sudo docker ps
open "$(terraform output -raw web_url)"
terraform plan -var "vm_size=Standard_B2als_v2"   # variable from the command line: 1 to change
terraform destroy
```

- No credentials in the code: the `azurerm` provider uses the Azure CLI login. Provider 4.x requires `subscription_id`, which is passed through `TF_VAR_subscription_id`.
- Azure for Students only allows `polandcentral`, `francecentral`, `norwayeast`, `spaincentral` and `germanywestcentral`. `Standard_B1s` is not available in Poland Central, so the default size is `Standard_B2ats_v2` (2 vCPU, 1 GiB, about $0.011/hour).
- Variables are set three ways: `TF_VAR_subscription_id`, `terraform.tfvars` (`prefix`, `vm_size`) and `-var` on the command line.
- `terraform.tfstate` and `.terraform/` are ignored by [`.gitignore`](labs/lab7/terraform/.gitignore); `.terraform.lock.hcl` is committed.

### Lab 8 — Ansible

The control node is the local Mac; Terraform creates three Ubuntu 24.04 VMs on Azure: `lb01` (nginx load balancer), `app01` and `app02` (Apache).

```bash
brew install ansible
ssh-keygen -t ed25519 -f ~/.ssh/ansible_lab8 -C "lab8-ansible" -N ""   # no passphrase: Ansible connects to several hosts at once

cd labs/lab8/terraform
export TF_VAR_subscription_id=$(az account show --query id -o tsv)
terraform init
terraform apply                      # 14 resources
terraform output public_ips
```

Put the new public IPs into `ansible_host=` in [`development.txt`](labs/lab8/ansible/development.txt) (the IPs there are from the run in the report), connect once to each VM to accept its host key (`ssh -i ~/.ssh/ansible_lab8 azureuser@<ip> hostname`), then:

```bash
cd labs/lab8/ansible
ansible -m ping all
ansible-playbook playbooks/webserver.yml
ansible-playbook playbooks/loadbalancer.yml
for i in 1 2 3 4; do curl -s http://<lb01-ip>; echo; done   # Server 1 / Server 2 in turn

cd ../terraform && terraform destroy
```

- Azure for Students quotas in Poland Central are 6 vCPUs and 3 Standard public IPv4 addresses, exactly enough for three `Standard_B2ats_v2` VMs with one public IP each.
- The VMs use `for_each` over `vm_names`; `computer_name` sets the hostnames, so `lb01` resolves `app01` and `app02` through Azure's internal DNS and the nginx template can use hostnames.
- The NSG is attached to the subnet, so the SSH and HTTP rules cover all three VMs.
- Ansible 15 on Homebrew's Python prints a `CryptographyDeprecationWarning` about DSA on every run. It is harmless; hide it with `export PYTHONWARNINGS="ignore:DSA is deprecated"`.
