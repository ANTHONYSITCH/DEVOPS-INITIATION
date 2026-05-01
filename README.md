# Projet Bonjour - WSL + Docker + Terraform + Ansible + Kubernetes (EKS)

Ce projet est une initiation DevOps complete:

- une application Python Flask expose une route HTTP qui repond "Bonjour..."
- Docker emballe l'application dans une image
- Terraform cree l'infrastructure cloud AWS (VPC + EKS)
- Ansible deploie l'application sur Kubernetes
- Kubernetes execute et expose l'application via un LoadBalancer public

L'objectif est d'avoir un deploiement cloud reproductible, de bout en bout, depuis WSL.

## 0) Prerequis et contexte

Tu dois avoir:

- Windows avec WSL (Ubuntu recommande)
- un compte AWS avec droits suffisants (EKS, VPC, IAM, EC2, ELB)
- un compte DockerHub
- un moyen de facturation AWS actif

Important:

- ce projet cree de vraies ressources cloud facturables
- pense a detruire l'infrastructure apres test
- ne commit jamais tes credentials ou secrets

## 1) Positionnement dans le projet (WSL)

Ouvre ton terminal WSL et place-toi dans le dossier:

```bash
cd "/mnt/c/Users/MITSON INFORMATIQUE/Desktop/STAGE MOSAIK/DEVOPS"
chmod +x scripts/*.sh
```

Explication:

- `cd ...` te place dans le projet stocke sur ton disque Windows
- `chmod +x scripts/*.sh` rend executables les scripts Bash du projet

## 2) Installation des outils dans WSL

Lance:

```bash
./scripts/setup_wsl.sh
```

Ce script installe automatiquement:

- dependances systeme Ubuntu utiles au scripting
- Terraform
- Ansible
- kubectl
- AWS CLI
- collection Ansible `kubernetes.core`

Validation rapide apres installation:

```bash
python3 --version
terraform version
ansible --version
kubectl version --client
docker --version
aws --version
```

## 3) Configuration des acces cloud et registry

### 3.1 AWS

Configure AWS CLI:

```bash
aws configure
```

Tu fournis:

- `AWS Access Key ID`
- `AWS Secret Access Key`
- `Default region name` (ex: `eu-west-3`)
- `Default output format` (ex: `json`)

### 3.2 DockerHub

Connecte-toi pour autoriser le push d'image:

```bash
docker login
```

## 4) Variables d'environnement de deploiement

Definis les variables avant le lancement:

```bash
export DOCKERHUB_USER="ton_user_dockerhub"
export DOCKERHUB_REPO="hello-devops"
export AWS_REGION="eu-west-3"
export CLUSTER_NAME="hello-eks"
```

Role de chaque variable:

- `DOCKERHUB_USER`: proprietaire du repository DockerHub
- `DOCKERHUB_REPO`: nom du repo image
- `AWS_REGION`: region AWS ou sera cree EKS
- `CLUSTER_NAME`: nom logique du cluster Kubernetes

## 5) Lancement du deploiement cloud complet

Commande unique:

```bash
./scripts/deploy_all.sh
```

Le script execute 6 phases:

1. Build Docker de l'app Flask (`app/`)
2. Push de l'image vers DockerHub
3. `terraform init` puis `terraform apply` (creation VPC + EKS)
4. `aws eks update-kubeconfig` (connexion kubectl au cluster)
5. `ansible-playbook deploy.yml` (creation namespace/deployment/service)
6. affichage du service Kubernetes expose

Temps moyen:

- 10 a 25 minutes selon la creation du cluster EKS et la disponibilite AWS

## 6) Verification fonctionnelle apres deploiement

Controle des objets Kubernetes:

```bash
kubectl -n hello get pods
kubectl -n hello get deploy hello-app
kubectl -n hello get svc hello-service
```

Recuperation de l'IP publique:

- regarde la colonne `EXTERNAL-IP` du service `hello-service`
- attends si la valeur est `pending`

Test HTTP:

```bash
curl http://<EXTERNAL-IP>
```

Reponse attendue:

- le message "Bonjour depuis Docker + Kubernetes + Terraform + Ansible!"

## 7) Comment fonctionne chaque couche (vue detaillee)

### 7.1 Application (`app/`)

- `main.py`: API Flask avec `/` et `/health`
- `requirements.txt`: dependance `flask`
- `Dockerfile`: recette de build de l'image

### 7.2 Docker

- construit une image portable de l'app
- garantit la meme execution en local, CI/CD et cloud
- publie l'image dans DockerHub pour Kubernetes

### 7.3 Terraform (`terraform/`)

- cree l'infrastructure AWS de maniere declarative
- module VPC: reseau prive/public, subnets, NAT
- module EKS: cluster Kubernetes + node group
- produit des outputs utiles (cluster/endpoint)

### 7.4 Ansible (`ansible/`)

- applique les manifests Kubernetes
- injecte dynamiquement l'image Docker dans le deployment
- attend que le rollout du deployment soit termine

### 7.5 Kubernetes (`k8s/`)

- `namespace.yaml`: isolation logique (`hello`)
- `deployment.yaml`: 2 replicas de l'app + probes de sante
- `service.yaml`: `LoadBalancer` pour exposition internet

## 8) Arborescence du projet

```text
DEVOPS/
  app/
    main.py
    requirements.txt
    Dockerfile
  k8s/
    namespace.yaml
    deployment.yaml
    service.yaml
  terraform/
    versions.tf
    variables.tf
    main.tf
    outputs.tf
  ansible/
    ansible.cfg
    inventory.ini
    deploy.yml
  scripts/
    setup_wsl.sh
    deploy_all.sh
  .gitignore
  README.md
```

## 9) Arret et destruction (tres important)

Pour eviter des couts inutiles AWS, detruis l'infra apres tes tests:

```bash
cd terraform
terraform destroy -auto-approve
```

Tu peux aussi verifier qu'il ne reste plus:

- cluster EKS
- node groups
- load balancer
- ressources reseau associees

## 10) Publication Git (initiation portfolio)

Le projet est adapte a un premier repo DevOps.

Bonnes pratiques avant push:

- verifier `git status`
- garder `.gitignore` (deja ajoute)
- ne jamais commiter de credentials
- decrire le workflow dans ce README

Exemple de sequence:

```bash
git init
git add .
git commit -m "Init projet DevOps WSL Docker Terraform Ansible Kubernetes"
```